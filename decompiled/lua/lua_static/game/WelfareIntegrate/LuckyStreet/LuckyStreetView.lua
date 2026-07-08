-- @Author:fenghaibin 
-- @Date: 2021-07-01
-- @Description: 好运街 主页面

local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LuckyStreetView = class("LuckyStreetView", function() 
    return cc.Layer:create() 
end)

function LuckyStreetView:ctor(viewSize)
    utils.getExtendClass( "Template_ui" ):create(self,"LuckyStreetView.ccbi",0,viewSize,true,
    {'onShowDesBtn'})
	self:initView() 
end

function LuckyStreetView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.WelfareIntegrate.LuckyStreet.LuckyStreetMgr").getInstance()
    end
    return self.m_mgrIns
end

function LuckyStreetView:initView()
    self:initStaticTxt()
    self:initClickTime()
    self:initTableView()
    self:getMgrIns():getEvent('refreshView'):add(self.refreshView,self)
    self:getMgrIns():reqData()
    -- self:refreshView()
end

function LuckyStreetView:initStaticTxt()
    local staticTextArr = {
		{self.ui.m_headTxt,getLang('690192') },
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end
end

function LuckyStreetView:initClickTime( )
    local tomorrowtime = GlobalDataCtr.getTomorrowTime()
    cc.UserDefault:getInstance():setIntegerForKey(self:getMgrIns():getViewKey(), tomorrowtime)
end

function LuckyStreetView:refreshView(data)
    if table.isNilOrEmpty(data) then
        return
    end
    self.m_data = data
    local result = data.result
    local tableData = {}
    local groupTotal = atoi(data.groupTotal)
    for i = 1, groupTotal do
        local tmpData = result and result[i] or {}
        table.insert(tableData, tmpData)
    end
    self:setTableViewDataSource("m_contentTable", tableData)
end

function LuckyStreetView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.WelfareIntegrate.LuckyStreet.LuckyStreetCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "LuckyStreetCell")
end

function LuckyStreetView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function LuckyStreetView:onCleanup()
    self:getMgrIns():getEvent('refreshView'):remove(self.refreshView,self)
end

function LuckyStreetView:onEnter()
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
end

function LuckyStreetView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function LuckyStreetView:payFinished()
    self:getMgrIns():reqData()
end

return LuckyStreetView