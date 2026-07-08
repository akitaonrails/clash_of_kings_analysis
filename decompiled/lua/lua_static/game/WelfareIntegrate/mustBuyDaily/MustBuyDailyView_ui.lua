-- @Author:fenghaibin 
-- @Date: 2020-01-06
-- @Description: 每日必买主页面ui类

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local MustBuyDailyView_ui = class("MustBuyDailyView_ui")

--#ui propertys


--#function
function MustBuyDailyView_ui:create(owner, viewType, paramTable)
	local ret = MustBuyDailyView_ui.new()
	CustomUtility:LoadUi("integrateFirstChargeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MustBuyDailyView_ui:initLang()
end

function MustBuyDailyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MustBuyDailyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MustBuyDailyView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.WelfareIntegrate.mustBuyDaily.MustBuyDailyLayer", 1, 1, "MustBuyDailyLayer")
end

function MustBuyDailyView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MustBuyDailyView_ui

