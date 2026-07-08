-- @Author:fenghaibin 
-- @Date: 2020-10-27
-- @Description: 幸运轮盘获奖信息列表view

local LuckyRouletteAllNoticeView = class("LuckyRouletteAllNoticeView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function LuckyRouletteAllNoticeView:create(data)
    local view = LuckyRouletteAllNoticeView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"LuckyRouletteAllNoticeView.ccbi",0,viewSize,true,
        {"onOkBtnClick"})
    if view:initView(data) then
        return view
    end
end

function LuckyRouletteAllNoticeView:initView(data)
    self.m_data = data
    self:registerTouchFuncs()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOk, getLang("101274"))
    self.ui.m_titleTxt:setString(getLang("102105"))
    self:initTableView()
    self:refreshView(data)
	return true
end

function LuckyRouletteAllNoticeView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.LuckyRoulette.LuckyRouletteAllNoticeCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
		5, "LuckyRouletteAllNoticeCell")
end

function LuckyRouletteAllNoticeView:refreshView(data)
    self:setTableViewDataSource("m_contentTable", data)
end

function LuckyRouletteAllNoticeView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function LuckyRouletteAllNoticeView:closeSelf()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    PopupViewController:call("removePopupView", self)
end

function LuckyRouletteAllNoticeView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchBg, x, y) then
        self.touchType = 1
    end
    return true
end

function LuckyRouletteAllNoticeView:onTouchMoved(x, y)
end

function LuckyRouletteAllNoticeView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchBg, x, y)==false then
        self:closeSelf()
    end
end

function LuckyRouletteAllNoticeView:onOkBtnClick()
    self:closeSelf()
end

return LuckyRouletteAllNoticeView