// Load Last Checkpoint Preview
// Shows the main menu's Continue save preview next to "Load last checkpoint" on the death menu.
module LoadLastCheckpointPreview

@addField(DeathMenuGameController)
private let m_llcpTooltip: wref<ContinueGameTooltip>;

@addField(DeathMenuGameController)
private let m_llcpButton: wref<inkWidget>;

@addField(DeathMenuGameController)
private let m_llcpHovered: Bool;

@addField(DeathMenuGameController)
private let m_llcpRegistered: Bool;

@addField(DeathMenuGameController)
private let m_llcpSetupDone: Bool;

@wrapMethod(DeathMenuGameController)
protected cb func OnInitialize() -> Bool {
  wrappedMethod();
  this.LlcpSetup();
}

@wrapMethod(DeathMenuGameController)
protected cb func OnUninitialize() -> Bool {
  let handler: wref<inkISystemRequestsHandler> = this.GetSystemRequestsHandler();
  if this.m_llcpRegistered {
    handler.UnregisterFromCallback(n"OnSavesForLoadReady", this, n"OnLlcpSavesReady");
    handler.UnregisterFromCallback(n"OnSaveMetadataReady", this, n"OnLlcpSaveMetadataReady");
    this.m_llcpRegistered = false;
  };
  if IsDefined(this.m_llcpButton) {
    this.m_llcpButton.UnregisterFromCallback(n"OnEnter", this, n"OnLlcpButtonEnter");
    this.m_llcpButton.UnregisterFromCallback(n"OnLeave", this, n"OnLlcpButtonLeave");
  };
  wrappedMethod();
}

@addMethod(DeathMenuGameController)
private final func LlcpSetup() -> Void {
  let container: ref<inkFlex>;
  let wrapper: wref<inkCompoundWidget>;
  // OnInitialize runs twice on a modded menu (seen in game): set up once.
  if this.m_llcpSetupDone {
    return;
  };
  this.m_llcpSetupDone = true;
  // "Load last checkpoint" is only listed (as the first item) when a checkpoint exists.
  if !this.GetSystemRequestsHandler().HasLastCheckpoint() {
    return;
  };
  // The menu list's parent. Appending there keeps the child indices the menu animations use.
  wrapper = this.GetRootCompoundWidget().GetWidget(n"wrapper") as inkCompoundWidget;
  if !IsDefined(wrapper) {
    return;
  };
  this.LlcpHookButton();
  // Same place against the first item as on the main menu (measured in game: just right of the item, a little above it).
  container = new inkFlex();
  container.SetName(n"llcpContinueTooltip");
  container.SetAnchor(inkEAnchor.CenterLeft);
  container.SetMargin(992.00, -134.00, 0.00, 0.00);
  container.SetInteractive(false);
  container.Reparent(wrapper);
  this.AsyncSpawnFromExternal(container, r"base\\gameplay\\gui\\fullscreen\\main_menu\\singleplayer_menu.inkwidget", n"ContinueTooltip", this, n"OnLlcpTooltipSpawned");
}

// The list builds its item widgets after OnInitialize, so this is retried until the first item exists.
@addMethod(DeathMenuGameController)
private final func LlcpHookButton() -> Void {
  if IsDefined(this.m_llcpButton) {
    return;
  };
  this.m_llcpButton = inkCompoundRef.GetWidgetByIndex(this.m_menuList, 0);
  if IsDefined(this.m_llcpButton) {
    this.m_llcpButton.RegisterToCallback(n"OnEnter", this, n"OnLlcpButtonEnter");
    this.m_llcpButton.RegisterToCallback(n"OnLeave", this, n"OnLlcpButtonLeave");
  };
}

@wrapMethod(DeathMenuGameController)
protected cb func OnIntroFinished(proxy: ref<inkAnimProxy>) -> Bool {
  // Before the vanilla cursor snap, so the snap onto the first item counts as a hover.
  this.LlcpHookButton();
  wrappedMethod(proxy);
}

@addMethod(DeathMenuGameController)
protected cb func OnLlcpTooltipSpawned(widget: ref<inkWidget>, userData: ref<IScriptable>) -> Bool {
  let handler: wref<inkISystemRequestsHandler> = this.GetSystemRequestsHandler();
  this.m_llcpTooltip = widget.GetController() as ContinueGameTooltip;
  if !IsDefined(this.m_llcpTooltip) {
    widget.SetVisible(false);
    return false;
  };
  this.LlcpHookButton();
  widget.SetVisible(this.m_llcpHovered);
  handler.RegisterToCallback(n"OnSavesForLoadReady", this, n"OnLlcpSavesReady");
  handler.RegisterToCallback(n"OnSaveMetadataReady", this, n"OnLlcpSaveMetadataReady");
  this.m_llcpRegistered = true;
  handler.RequestSavesForLoad();
}

@addMethod(DeathMenuGameController)
protected cb func OnLlcpSavesReady(saves: [String]) -> Bool {
  let preview: wref<inkImage>;
  if !IsDefined(this.m_llcpTooltip) {
    return false;
  };
  this.LlcpHookButton();
  if ArraySize(saves) > 0 {
    // Index 0 is the newest save, the one "Load last checkpoint" loads.
    preview = this.m_llcpTooltip.GetPreviewImageWidget();
    if IsDefined(preview) {
      this.GetSystemRequestsHandler().RequestSavedGameScreenshot(0, preview);
    };
  } else {
    this.m_llcpTooltip.GetRootWidget().SetVisible(false);
  };
}

@addMethod(DeathMenuGameController)
protected cb func OnLlcpSaveMetadataReady(info: ref<SaveMetadataInfo>) -> Bool {
  let customization: ref<gameuiICharacterCustomizationSystem>;
  if !IsDefined(this.m_llcpTooltip) || info.saveIndex != 0 {
    return false;
  };
  if info.isValid {
    customization = GameInstance.GetCharacterCustomizationSystem(this.GetPlayerControlledObject().GetGame());
    this.m_llcpTooltip.SetMetadata(info, this.IsEnableModVerification(), IsEP1());
    this.m_llcpTooltip.CheckThumbnailCensorship(!customization.IsNudityAllowed(), false);
  } else {
    this.m_llcpTooltip.SetInvalid(info);
  };
}

@addMethod(DeathMenuGameController)
protected cb func OnLlcpButtonEnter(evt: ref<inkPointerEvent>) -> Bool {
  this.m_llcpHovered = true;
  if IsDefined(this.m_llcpTooltip) {
    this.m_llcpTooltip.GetRootWidget().SetVisible(true);
  };
}

@addMethod(DeathMenuGameController)
protected cb func OnLlcpButtonLeave(evt: ref<inkPointerEvent>) -> Bool {
  this.m_llcpHovered = false;
  if IsDefined(this.m_llcpTooltip) {
    this.m_llcpTooltip.GetRootWidget().SetVisible(false);
  };
}
