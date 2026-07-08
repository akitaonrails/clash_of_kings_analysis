

local MiniGameView = class("MiniGameView", function() return PopupBaseView:create() end)


function MiniGameView:create(gameId)
    local view = MiniGameView.new()
    Drequire("game.minigame.MiniGameView_ui"):create(view, 5)
    if view:initView(gameId) then return view end
end

function MiniGameView:initView(gameId)
    self:call("setModelLayerOpacity", 0)
    local config = luaXmlController:getGroupByKey('luaxml_minigame')
    local gameConfig = config[gameId]
    if gameConfig == nil then 
        Dprint("game not found! ".. gameId)
        return false
    end
    local gameUrl = gameConfig.url
    if gameConfig.param ~= nil then 
        gameUrl = gameUrl .. "?" .. gameConfig.param
    end

    self.WebViewInstance = CCWebView:call("create",  ccp(0, 0), cc.Director:getInstance():getIFWinSize(), self.ui.m_webNode)
    self.WebViewInstance:call("loadUrl",  gameUrl)
    return true
end

function MiniGameView:closeSelfView()
    self:call("closeSelf")
end

function MiniGameView:onEnter()
    registerScriptObserver(self, self.closeSelfView, "MSG_MINI_GAME_CLOSE")
end

function MiniGameView:onExit()
    unregisterScriptObserver(self, "MSG_MINI_GAME_CLOSE")
end

return MiniGameView