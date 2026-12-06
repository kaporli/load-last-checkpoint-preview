// Death Save Preview
// Shows the main menu's Continue save preview next to "Load last checkpoint" on the death menu.
module DeathSavePreview

@addField(DeathMenuGameController)
private let m_dspTooltip: wref<ContinueGameTooltip>;

@addField(DeathMenuGameController)
private let m_dspButton: wref<inkWidget>;

@addField(DeathMenuGameController)
private let m_dspHovered: Bool;

@addField(DeathMenuGameController)
private let m_dspRegistered: Bool;

@addField(DeathMenuGameController)
private let m_dspSetupDone: Bool;

@wrapMethod(DeathMenuGameController)
protected cb func OnInitialize() -> Bool {
  wrappedMethod();
  this.DspSetup();
}

@wrapMethod(DeathMenuGameController)
protected cb func OnUninitialize() -> Bool {
  let handler: wref<inkISystemRequestsHandler> = this.GetSystemRequestsHandler();
  if this.m_dspRegistered {
    handler.UnregisterFromCallback(n"OnSavesForLoadReady", this, n"OnDspSavesReady");
    handler.UnregisterFromCallback(n"OnSaveMetadataReady", this, n"OnDspSaveMetadataReady");
    this.m_dspRegistered = false;
  };
  if IsDefined(this.m_dspButton) {
    this.m_dspButton.UnregisterFromCallback(n"OnEnter", this, n"OnDspButtonEnter");
    this.m_dspButton.UnregisterFromCallback(n"OnLeave", this, n"OnDspButtonLeave");
  };
  wrappedMethod();
}

@addMethod(DeathMenuGameController)
private final func DspSetup() -> Void {
  let container: ref<inkFlex>;
  let wrapper: wref<inkCompoundWidget>;
  // OnInitialize runs twice on a modded menu (seen in game): set up once.
  if this.m_dspSetupDone {
    return;
  };
  this.m_dspSetupDone = true;
  // "Load last checkpoint" is only listed (as the first item) when a checkpoint exists.
  if !this.GetSystemRequestsHandler().HasLastCheckpoint() {
    return;
  };
  // The menu list's parent. Appending there keeps the child indices the menu animations use.
  wrapper = this.GetRootCompoundWidget().GetWidget(n"wrapper") as inkCompoundWidget;
  if !IsDefined(wrapper) {
    return;
  };
  this.DspHookButton();
  // Same place against the first item as on the main menu (measured in game: just right of the item, a little above it).
  container = new inkFlex();
  container.SetName(n"dspContinueTooltip");
  container.SetAnchor(inkEAnchor.CenterLeft);
  container.SetMargin(992.00, -134.00, 0.00, 0.00);
  container.SetInteractive(false);
  container.Reparent(wrapper);
  this.AsyncSpawnFromExternal(container, r"base\\gameplay\\gui\\fullscreen\\main_menu\\singleplayer_menu.inkwidget", n"ContinueTooltip", this, n"OnDspTooltipSpawned");
}

// The list builds its item widgets after OnInitialize, so this is retried until the first item exists.
@addMethod(DeathMenuGameController)
private final func DspHookButton() -> Void {
  if IsDefined(this.m_dspButton) {
    return;
  };
  this.m_dspButton = inkCompoundRef.GetWidgetByIndex(this.m_menuList, 0);
  if IsDefined(this.m_dspButton) {
    this.m_dspButton.RegisterToCallback(n"OnEnter", this, n"OnDspButtonEnter");
    this.m_dspButton.RegisterToCallback(n"OnLeave", this, n"OnDspButtonLeave");
  };
}

@wrapMethod(DeathMenuGameController)
protected cb func OnIntroFinished(proxy: ref<inkAnimProxy>) -> Bool {
  // Before the vanilla cursor snap, so the snap onto the first item counts as a hover.
  this.DspHookButton();
  wrappedMethod(proxy);
}

@addMethod(DeathMenuGameController)
protected cb func OnDspTooltipSpawned(widget: ref<inkWidget>, userData: ref<IScriptable>) -> Bool {
  let handler: wref<inkISystemRequestsHandler> = this.GetSystemRequestsHandler();
  this.m_dspTooltip = widget.GetController() as ContinueGameTooltip;
  if !IsDefined(this.m_dspTooltip) {
    widget.SetVisible(false);
    return false;
  };
  this.DspHookButton();
  widget.SetVisible(this.m_dspHovered);
  handler.RegisterToCallback(n"OnSavesForLoadReady", this, n"OnDspSavesReady");
  handler.RegisterToCallback(n"OnSaveMetadataReady", this, n"OnDspSaveMetadataReady");
  this.m_dspRegistered = true;
  handler.RequestSavesForLoad();
}

@addMethod(DeathMenuGameController)
protected cb func OnDspSavesReady(saves: [String]) -> Bool {
  let preview: wref<inkImage>;
  if !IsDefined(this.m_dspTooltip) {
    return false;
  };
  this.DspHookButton();
  if ArraySize(saves) > 0 {
    // Index 0 is the newest save, the one "Load last checkpoint" loads.
    preview = this.m_dspTooltip.GetPreviewImageWidget();
    if IsDefined(preview) {
      this.GetSystemRequestsHandler().RequestSavedGameScreenshot(0, preview);
    };
  } else {
    this.m_dspTooltip.GetRootWidget().SetVisible(false);
  };
}

@addMethod(DeathMenuGameController)
protected cb func OnDspSaveMetadataReady(info: ref<SaveMetadataInfo>) -> Bool {
  let customization: ref<gameuiICharacterCustomizationSystem>;
  if !IsDefined(this.m_dspTooltip) || info.saveIndex != 0 {
    return false;
  };
  if info.isValid {
    customization = GameInstance.GetCharacterCustomizationSystem(this.GetPlayerControlledObject().GetGame());
    this.m_dspTooltip.SetMetadata(info, this.IsEnableModVerification(), IsEP1());
    this.m_dspTooltip.CheckThumbnailCensorship(!customization.IsNudityAllowed(), false);
  } else {
    this.m_dspTooltip.SetInvalid(info);
  };
}

@addMethod(DeathMenuGameController)
protected cb func OnDspButtonEnter(evt: ref<inkPointerEvent>) -> Bool {
  this.m_dspHovered = true;
  if IsDefined(this.m_dspTooltip) {
    this.m_dspTooltip.GetRootWidget().SetVisible(true);
  };
}

@addMethod(DeathMenuGameController)
protected cb func OnDspButtonLeave(evt: ref<inkPointerEvent>) -> Bool {
  this.m_dspHovered = false;
  if IsDefined(this.m_dspTooltip) {
    this.m_dspTooltip.GetRootWidget().SetVisible(false);
  };
}
