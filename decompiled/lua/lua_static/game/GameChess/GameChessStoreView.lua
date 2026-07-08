--对战棋  对战界面
local GameChessStoreView = class("GameChessStoreView", PopupBaseView)

function GameChessStoreView:create()
    local view = GameChessStoreView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "GameChess_face")
    Drequire("game.GameChess.GameChessStoreView_ui"):create(view, 0)
    if view:initView() then return view end
end

function GameChessStoreView:ctor()
    self.ctrl = require("game.GameChess.GameChessController").getInstance()
    
end

function GameChessStoreView:initView()
  
    self.ctrl:reqShopData()
    return true
end

function GameChessStoreView:refreshCoin()
    self.ui:setTableViewDataSource("m_tbStore", self.ctrl.storeItemIds)
    self.ui.m_lbStoreCoin:setString(self.ctrl.storeCoin)
end

function GameChessStoreView:onEnter()
    self:setTitleName(getLang("52045202"))
    
    registerScriptObserver(self, self.refreshCoin, "GameChess_buy")
end

function GameChessStoreView:onExit()
    
   
    unregisterScriptObserver(self, "GameChess_buy")
end

function GameChessStoreView:onClickBuy()
    self.ui.m_btnGoPK:setVisible(false)
   
end

return GameChessStoreView
