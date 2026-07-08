-- @Author:fenghaibin 
-- @Date: 2022-06-17
-- @Description: 王座重建活动 捐献
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local ThroneRebuildDonateView = class("ThroneRebuildDonateView", function( )
    return PopupBaseView:create()
end)

function ThroneRebuildDonateView:ctor()
    utils.getExtendClass("Template_ui"):create(self,"ThroneRebuildDonateView.ccbi",0,nil,true)
	self:initView()
end

function ThroneRebuildDonateView:initView()
    self:getMgrIns():getEvent('refreshDonateViewEvent'):add(self.refreshView,self)
    self:initTableView()
	self:getMgrIns():reqDonateInfo()
end

function ThroneRebuildDonateView:refreshView()
    local score = self:getMgrIns():getCurDataMem('score')
    self.ui.m_lbScore:setString(getLang("52247526") .. ':' .. score)
    local donateItems = self:getMgrIns():getDonateItems()
    local offset = self.ui.m_contentTable:getContentOffset()
	self:setTableViewDataSource("m_contentTable", donateItems)
	if not self.m_hadInit then
		self.m_hadInit = true
	else
		self.ui.m_contentTable:setContentOffset(offset)
	end
end

function ThroneRebuildDonateView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.ThroneRebuild.ThroneRebuildMgr").getInstance()
    end
    return self.m_mgrIns
end

function ThroneRebuildDonateView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.ThroneRebuild.ThroneRebuildDonateCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "ThroneRebuildDonateCell")
end

function ThroneRebuildDonateView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function ThroneRebuildDonateView:onEnter()
    registerScriptObserver(self, self.refreshView, MSG_TOOL_CHANGE)
    self.ui.m_titleTxt:setString(getLang('52045265'))
    UIComponent:call("showPopupView", 1)
end

function ThroneRebuildDonateView:onExit()
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
    self:getMgrIns():getEvent('refreshDonateViewEvent'):remove(self.refreshView,self)
end


return ThroneRebuildDonateView