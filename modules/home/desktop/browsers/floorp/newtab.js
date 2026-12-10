
// one new tab per workspace: opening another closes the old one
Services.obs.addObserver(win =>
{
  const gb = win.gBrowser;
  if (!gb)
  {
    return;
  }
  gb.addTabsProgressListener(
  {
    onLocationChange(browser, progress, request, location)
    {
      if (!progress.isTopLevel || location.spec !== "@home@")
      {
        return;
      }
      for (const tab of gb.visibleTabs)
      {
        if (tab.linkedBrowser !== browser && !tab.pinned && tab.linkedBrowser.currentURI.spec === "@home@")
        {
          gb.removeTab(tab);
        }
      }
    },
  });
}, "browser-delayed-startup-finished");
