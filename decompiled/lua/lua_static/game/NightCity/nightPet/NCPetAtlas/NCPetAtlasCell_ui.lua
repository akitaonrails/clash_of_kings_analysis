----------------------------
-- Author: Elex
-- Date: 2021-10-28 Thursday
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
local NCPetAtlasCell_ui = class("NCPetAtlasCell_ui")

--#ui propertys


--#function
function NCPetAtlasCell_ui:create(owner, viewType, paramTable)
	local ret = NCPetAtlasCell_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("NCPetAtlasCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NCPetAtlasCell_ui:initLang()
end

function NCPetAtlasCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetAtlasCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetAtlasCell_ui:onControlButton46(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton46", pSender, event)
end

function NCPetAtlasCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.NightCity.nightPet.NCPetAtlas.NCPetAtlasPet", 0, 4, "NCPetAtlasPet")
end

function NCPetAtlasCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NCPetAtlasCell_ui

