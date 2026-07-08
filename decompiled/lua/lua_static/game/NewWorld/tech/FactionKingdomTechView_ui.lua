----------------------------
-- Author: Elex
-- Date: 2022-09-30 Friday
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
local FactionKingdomTechView_ui = class("FactionKingdomTechView_ui")

--#ui propertys


--#function
function FactionKingdomTechView_ui:create(owner, viewType, paramTable)
	local ret = FactionKingdomTechView_ui.new()
	CustomUtility:LoadUi("FactionKingdomTechView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FactionKingdomTechView_ui:initLang()
end

function FactionKingdomTechView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionKingdomTechView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionKingdomTechView_ui:onRecBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRecBtnClick", pSender, event)
end

function FactionKingdomTechView_ui:initTableView()
	TableViewSmoker:createView(self, "m_List", "game.NewWorld.tech.FactionKingdomTechCell", 1, 10, "FactionKingdomTechCell")
end

function FactionKingdomTechView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FactionKingdomTechView_ui

