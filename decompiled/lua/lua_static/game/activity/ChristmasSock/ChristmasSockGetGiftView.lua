local ChristmasSockRewardCell = Drequire("game.activity.ChristmasSock.ChristmasSockRewardCell")
local ChristmasSockGetGiftView = class("ChristmasSockGetGiftView",
    function()
        return PopupBaseView:create()
    end
)
ChristmasSockGetGiftView.__index = ChristmasSockGetGiftView
function ChristmasSockGetGiftView:create(param)
    local view = ChristmasSockGetGiftView.new()
    Drequire("game.activity.ChristmasSock.ChristmasSockGetGiftView_ui"):create(view, 0)
    if view:initView(param) then
        return view
    end
end

function ChristmasSockGetGiftView:initView(param)
    self.ctrl = require("game.activity.ChristmasSock.ChristmasSockController").getInstance()
    --CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("52665510"))
    self.ui.m_greetingLabel:setString("52665513")
    self.m_selectRwd = {}
    self:registerTouchFuncs()
    self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_listNode:addChild(self.m_tableView)
    self.ui.m_listNode:addChild(self.m_tableView)
    self.m_data = param
    self.m_reward = string.split(self.m_data.rewards,"|")
    self.ui.m_greetingLabel:setColor(cc.c3b(89,34,0))
    --self.ui.m_buttonLabel:setColor(cc.c3b(89,34,0))
    self.ui.m_buttonLabel:setString(getLang("52665568"))
   
    self:refreshView()
    self.m_isGet = false; -- 是否操作了领取
    return true
end

function ChristmasSockGetGiftView:refreshView()
    local senderName = self.m_data.senderName == "NPC" and getLang("3000002") or self.m_data.senderName
    self.ui.m_greetingLabel:setString(getLang("52665523"))
    self.ui.m_greeting:setString(getLang(self.m_data.blessing))
    self.ui.m_userName:setString(senderName)
    self.ui.m_greeting:setColor(cc.c3b(89,34,0))
    self.ui.m_userName:setColor(cc.c3b(89,34,0))
    --玩家头像
    local headBg = CCLoadSprite:call("createSprite", "Activities_icon_frame1.png")
    headBg:setScale(0.7)
    self.ui.m_avatarNode:addChild( headBg )
    local info_pic      = self.m_data.senderPic
    local info_picVer   = 0
    local info_uid      = self.m_data.senderUid
    local info_picfraId = ""
    if info_pic == "" then
        info_pic = "hero_ajiasha_icon"
    end
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 50)
    self.ui.m_avatarNode:addChild( headIcon )
    self.m_tableView:reloadData()
end

function ChristmasSockGetGiftView:tableCellAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.m_reward then return end
    local  cell = ChristmasSockRewardCell:create()
    if cell then
        cell:refreshCell(self.m_reward[luaIdx])
    end
	return cell
end

function ChristmasSockGetGiftView:cellSizeForTable(tabView, idx)
	return 70, 70
end

function ChristmasSockGetGiftView:numberOfCellsInTableView(tabView)
	return #self.m_reward
end

function ChristmasSockGetGiftView:onEnter()
    -- 获取数据
    registerScriptObserver(self, self.refreshData, MSG_GET_REWARD_DETAIL_BACK)
end

function ChristmasSockGetGiftView:onExit()
    self:onCloseButtonClick()
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function ChristmasSockGetGiftView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode, x, y) then
        return true
    end
    return false
end

function ChristmasSockGetGiftView:onTouchMoved(x, y)
end

function ChristmasSockGetGiftView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode, x, y) then
        PopupViewController:call("removePopupView", self)
     end
end

function ChristmasSockGetGiftView:onClickGet()
    if self.ctrl.m_receiveGiftCount >= self.ctrl.m_maxDailyGift then
        LuaController:flyHint("", "", getLang("52665521"))
        return
    end
    if self.ctrl.m_sendGiftCount < self.ctrl.m_maxDailyGift and self.ctrl.m_receiveGiftCount >= self.ctrl.m_sendGiftCount then
        LuaController:flyHint("", "", getLang("52665522"))
        return
    end
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local selfId = playerInfo:getProperty("uid")
    -- if tonumber(self.ctrl.m_receiveGiftCount) >= 3 then
    --     utils.requestServer('christmas_stock_festival.clear', {}, nil, function ( tbl )
       
    --     end )
    --     return
    -- end
    --self.m_isGet = true
    --self.ctrl:reqGetGift(self.m_data.uuid)
    --PopupViewController:call("removePopupView", self)
end

function ChristmasSockGetGiftView:onCloseButtonClick()
    -- 默认领取
    -- if self.m_isGet == false then
    --     self.ctrl:reqGetGift(self.m_data.uuid)
    -- end
    self.ctrl:rewardAction()
    PopupViewController:call("removePopupView", self)
end

function ChristmasSockGetGiftView:setRateBtnStatus(isVisible)
    self.ui.m_infoBtn:setVisible(isVisible)
end
--------------------------------------------- 月卡模块End ---------------------------------------------------------
return ChristmasSockGetGiftView



