----------------------------
-- Author: Elex
-- Date: 2018-09-05 Wednesday
----------------------------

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
local MAFJadeRabbitView_ui = class("MAFJadeRabbitView_ui")

--#ui propertys


--#function
function MAFJadeRabbitView_ui:create(owner, viewType, paramTable)
	local ret = MAFJadeRabbitView_ui.new()
	CustomUtility:LoadUi("MAFJadeRabbitView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MAFJadeRabbitView_ui:initLang()
end

function MAFJadeRabbitView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MAFJadeRabbitView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MAFJadeRabbitView_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function MAFJadeRabbitView_ui:onClickExchange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExchange", pSender, event)
end

function MAFJadeRabbitView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.MidAutumnFestival.MoonCakeRewardCell", 0, 10, "MoonCakeRewardCell")
end

function MAFJadeRabbitView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MAFJadeRabbitView_ui

