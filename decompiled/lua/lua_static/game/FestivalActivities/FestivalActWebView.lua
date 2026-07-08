
--黎明酒馆 看视频webview
local FestivalActWebView = class("FestivalActWebView", function()
        return PopupBaseView:create()
    end
)

function FestivalActWebView:create(urlParam, openType)
   local view = FestivalActWebView.new()
    Drequire("game.FestivalActivities.FestivalActWebView_ui"):create(view,1)
    if view:initView(urlParam, openType)  then
        return view
    end
  
end

function FestivalActWebView:initView(urlParam, openType)
    local url = require("game.activity.web.WebActivityManager").getInstance().getWebActivityViewByType(openType)
   -- url= "https://www.youtube.com/watch?v=bqBdyiRCq2s" 
    if urlParam and urlParam ~= "" then
        url = url.."&".. urlParam
    end
    local rotateAction = cc.RotateTo:create(0.5, 720)
    local rotate = cc.Repeat:create(rotateAction,5)
    local callFunc = cc.CallFunc:create(function (  )
          self.ui.loadingIcon:setVisible(false)
    end)
    self.ui.loadingIcon:runAction(cc.Sequence:create(rotate,callFunc))
   
    self.WebViewInstance = CCWebView:call("create",  ccp(0, 0), self.ui.webNode:getContentSize(), self.ui.webNode)
	self.WebViewInstance:call("loadUrl",  url)

    return true
end


function FestivalActWebView:onEnter()    
  
end

function FestivalActWebView:onExit()
    
    if self.WebViewInstance then
	   self.WebViewInstance:call("setVisible", false)
    end
   
end
function FestivalActWebView:onCloseBtnClick( ... )
      PopupViewController:call("removePopupView", self)
end

return FestivalActWebView