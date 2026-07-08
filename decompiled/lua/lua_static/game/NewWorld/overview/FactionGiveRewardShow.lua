-- @Description: 纷争战场 封赏页面展示

local FactionGiveRewardShow = class("FactionGiveRewardShow", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function FactionGiveRewardShow:ctor(params)
    CCLoadSprite:call("loadDynamicResourceByName", "FlopGift_face")
    utils.getExtendClass( "Template_ui" ):create(self,"FactionGiveRewardShow.ccbi",0,viewSize,true)
    self:initView(params)
    self:registerTouchFuncs()
end

function FactionGiveRewardShow:initView(params)
    local goodsName = utils.getItemNameByItemId( params.boxItemId )
    self.ui.m_titleTxt:setString(goodsName)
    self.m_rewardId = params.rewardId
    self:initTableView()
    self:updateView()
end

function FactionGiveRewardShow:updateView()
    if string.isNilOrEmpty(self.m_rewardId) then
        return
    end
    local rwd = GlobalData:call("getCachedRewardData", self.m_rewardId)
    local rwdData = arrayToLuaTable(rwd)
    if #rwdData == 0 then
        GlobalData:call("requestRewardData", self.m_rewardId)
        return
    end
    self:setTableViewDataSource("m_contentTable", rwdData)
end

function FactionGiveRewardShow:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.NewWorld.overview.FactionGiveRewardShowCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        6, "FactionGiveRewardShowCell")
end

function FactionGiveRewardShow:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function FactionGiveRewardShow:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBg, x, y) then
        self.touchType = 1
    end
    return true
end

function FactionGiveRewardShow:onTouchMoved(x, y)
end

function FactionGiveRewardShow:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBg, x, y)==false then
        self:closeSelf()
    end
end

function FactionGiveRewardShow:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function FactionGiveRewardShow:onEnter( ... )
    registerScriptObserver(self, self.updateView, "MSG_GET_REWARD_DETAIL_BACK")
end

function FactionGiveRewardShow:onExit( ... )
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

return FactionGiveRewardShow