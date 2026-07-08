----------------------------
-- Author: Elex
-- Date: 2021-01-29 Friday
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
local HeroPveMainView_v2_ui = class("HeroPveMainView_v2_ui")

--#ui propertys


--#function
function HeroPveMainView_v2_ui:create(owner, viewType, paramTable)
	local ret = HeroPveMainView_v2_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("HeroPveMainView_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HeroPveMainView_v2_ui:initLang()
end

function HeroPveMainView_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroPveMainView_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroPveMainView_v2_ui:onReButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReButtonClick", pSender, event)
end

function HeroPveMainView_v2_ui:onHeroListClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHeroListClick", pSender, event)
end

function HeroPveMainView_v2_ui:onClickReport(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReport", pSender, event)
end

function HeroPveMainView_v2_ui:onClickAttackAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAttackAll", pSender, event)
end

function HeroPveMainView_v2_ui:onStatusCardBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onStatusCardBtn", pSender, event)
end

function HeroPveMainView_v2_ui:onClickCheckAllReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCheckAllReward", pSender, event)
end

function HeroPveMainView_v2_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.Training.PveHeroSelectCell_2", 0, 10, "PveHeroSelectCell_2")
end

function HeroPveMainView_v2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeroPveMainView_v2_ui

