----------------------------
-- Author: Elex
-- Date: 2020-08-28 Friday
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
local MillionSoldiersView_ui = class("MillionSoldiersView_ui")

--#ui propertys


--#function
function MillionSoldiersView_ui:create(owner, viewType, paramTable)
	local ret = MillionSoldiersView_ui.new()
	CustomUtility:LoadUi("MillionSoldiersView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MillionSoldiersView_ui:initLang()
	ButtonSmoker:setText(self.m_btn1, "4249623")
	ButtonSmoker:setText(self.m_btn2, "52034105")
end

function MillionSoldiersView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MillionSoldiersView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MillionSoldiersView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function MillionSoldiersView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function MillionSoldiersView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.WelfareIntegrate.MillionSoldiers.MillionSoldiersCell", 1, 6, "MillionSoldiersCell")
end

function MillionSoldiersView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MillionSoldiersView_ui

