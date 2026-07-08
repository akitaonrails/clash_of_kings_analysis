-- @Author: yanwei
-- @Date: 2021-01-20 11:13:18
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-01-20 11:13:18
-- 电视墙更多
local LuckyPlatinumAllNoticeView = class("LuckyPlatinumAllNoticeView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function LuckyPlatinumAllNoticeView:create(data)
    local view = LuckyPlatinumAllNoticeView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"LuckyPlatinumAllNoticeView.ccbi",0,viewSize,true,
        {"onOkBtnClick"})
    if view:initView(data) then
        return view
    end
end

function LuckyPlatinumAllNoticeView:initView()
    self:registerTouchFuncs()
    self.control = require('game.WelfareIntegrate.LuckyPlatinum.LuckyPlatinumController'):getInstance()
    local data = self.control:getNoticeList()
    self.m_data = data
    self.m_data2 = bigData
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOk, getLang("101274"))
    self.ui.m_titleTxt:setString(getLang("102105"))
    self.ui.m_title2:setString(getLang("52097705"))-- 超级大奖
    self:initTableView()
    self:refreshView()

    local icon = self.control:getBigLuckIcon()
	self.ui.m_bigLuckIcon:setSpriteFrame(CCLoadSprite:call("loadResource", icon))
	return true
end

function LuckyPlatinumAllNoticeView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.WelfareIntegrate.LuckyPlatinum.LuckyPlatinumAllNoticeCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "LuckyPlatinumAllNoticeCell")
        
    TableViewSmoker:createView(self.ui, 
		"m_contentTable2", 
		"game.WelfareIntegrate.LuckyPlatinum.LuckyPlatinumAllNoticeCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
		5, "LuckyPlatinumAllNoticeCell")
end

function LuckyPlatinumAllNoticeView:refreshView()
    self:setTableViewDataSource("m_contentTable", self.m_data)
end

function LuckyPlatinumAllNoticeView:refreshFinalView()
    self:setTableViewDataSource("m_contentTable2", self.m_data2)
end

function LuckyPlatinumAllNoticeView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function LuckyPlatinumAllNoticeView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function LuckyPlatinumAllNoticeView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchBg, x, y) then
        self.touchType = 1
    end
    return true
end

function LuckyPlatinumAllNoticeView:onTouchMoved(x, y)
end

function LuckyPlatinumAllNoticeView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchBg, x, y)==false then
        self:closeSelf()
    end
end

function LuckyPlatinumAllNoticeView:onOkBtnClick()
    self:closeSelf()
end

function LuckyPlatinumAllNoticeView:onFinalLog(noticeList)
    -- 大奖弹幕
    self.m_data2 = noticeList
    self:refreshFinalView()
end

function LuckyPlatinumAllNoticeView:onEnter()
    gNotifierCenter:listen(Events.LuckyPlatinumFinalLog, self.onFinalLog, self)
    self.control:reqFinalLog()
end

function LuckyPlatinumAllNoticeView:onExit()
    gNotifierCenter:ignoreScope(self)
end

return LuckyPlatinumAllNoticeView