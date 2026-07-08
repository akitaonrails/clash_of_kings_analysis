local GofGiftLuckyGuyView = class("GofGiftLuckyGuyView", PopupBaseView)

function GofGiftLuckyGuyView.create()
	local view = GofGiftLuckyGuyView.new()
	Drequire("game.CommonPopup.RankActComponent.RankActDetailView_ui"):create(view, 0)
	if view:initView() then return view end
end

function GofGiftLuckyGuyView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_tableView", "game.WelfareIntegrate.godGift.GodGiftLuckyGuyCell", 1, 5, "GodGiftLuckyGuyCell")
end

function GofGiftLuckyGuyView:ctor()
    self.ctrl = require("game.WelfareIntegrate.godGift.GodGiftController").getInstance()
end

function GofGiftLuckyGuyView:initView()
    self.ui.m_labelTitle:setString(getLang("681004"))
    self.ctrl:getRecord()

    return true
end

function GofGiftLuckyGuyView:addLoadingAni()
	local loading = CCLoadSprite:call("createSprite", "loading_1.png")
    loading:setAnchorPoint(ccp(0.5, 0.5))
    loading:setTag(6868)

	local cSize = self.ui.m_tableView:getContentSize()
	loading:setPosition(ccp(cSize.width / 2, cSize.height / 2))

	local rotateAction = cc.RotateTo:create(0.5, 720)
	local rotateForever = cc.RepeatForever:create(rotateAction)
	loading:runAction(rotateForever)
	self.ui.m_tableView:addChild(loading, 1000000)
end

function GofGiftLuckyGuyView:removeLoadingAni()
    self.ui.m_tableView:removeChildByTag(6868)
end

function GofGiftLuckyGuyView:updateView(param)
    self:removeLoadingAni()

    local tbl = dictToLuaTable(param)
    tbl.history = tbl.history or {}
    if #tbl.history > 0 then
        self.ui:setTableViewDataSource("m_tableView", tbl.history)
    else
        self.ui.m_noDataTxt:setString(getLang("138130"))
    end
end

function GofGiftLuckyGuyView:onEnter()
    registerScriptObserver(self, self.updateView, "GodGiftLuckyGuyView:updateView")
end

function GofGiftLuckyGuyView:onExit()
    unregisterScriptObserver(self, "GodGiftLuckyGuyView:updateView")
end

function GofGiftLuckyGuyView:onClickBtnClose(  )
	PopupViewController:call("removePopupView", self)
end

function GofGiftLuckyGuyView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x ,y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function GofGiftLuckyGuyView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    PopupViewController:call("removePopupView", self)
end

return GofGiftLuckyGuyView