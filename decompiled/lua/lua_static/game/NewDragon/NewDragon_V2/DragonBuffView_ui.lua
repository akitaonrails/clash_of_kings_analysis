----------------------------
-- Author: Elex
-- Date: 2025-06-19 Thursday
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
local DragonBuffView_ui = class("DragonBuffView_ui")

--#ui propertys


--#function
function DragonBuffView_ui:create(owner, viewType, paramTable)
	local ret = DragonBuffView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBuffView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBuffView_ui:initLang()
	LabelSmoker:setText(self.m_lblTitle1, "164820")
	LabelSmoker:setText(self.m_lblTitle2, "190000")
	LabelSmoker:setText(self.m_lblTitle3, "4200148")
end

function DragonBuffView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBuffView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBuffView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableInfo", "game.NewDragon.NewDragon_V2.DragonBuffCell", 1, 5, "DragonBuffCell")
end

function DragonBuffView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBuffView_ui

