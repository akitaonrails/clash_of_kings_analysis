----------------------------
-- Author: Elex
-- Date: 2018-08-31 Friday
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
local DragonGarrisonView_ui = class("DragonGarrisonView_ui")

--#ui propertys


--#function
function DragonGarrisonView_ui:create(owner, viewType, paramTable)
	local ret = DragonGarrisonView_ui.new()
	CustomUtility:LoadUi("DragonGarrisonView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonGarrisonView_ui:initLang()
end

function DragonGarrisonView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonGarrisonView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonGarrisonView_ui:onBackBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBackBtn", pSender, event)
end

function DragonGarrisonView_ui:initTableView()
	TableViewSmoker:createView(self, "m_ListView", "game.NewDragon.NewDragon_V2.DragonGarrisonCell", 1, 5, "DragonGarrisonCell")
end

function DragonGarrisonView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonGarrisonView_ui

