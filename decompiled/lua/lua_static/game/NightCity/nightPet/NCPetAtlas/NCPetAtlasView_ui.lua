----------------------------
-- Author: Elex
-- Date: 2021-11-01 Monday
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
local NCPetAtlasView_ui = class("NCPetAtlasView_ui")

--#ui propertys


--#function
function NCPetAtlasView_ui:create(owner, viewType, paramTable)
	local ret = NCPetAtlasView_ui.new()
	CustomUtility:LoadUi("NCPetAtlasView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NCPetAtlasView_ui:initLang()
	ButtonSmoker:setText(self.m_btn11, "52237447")
end

function NCPetAtlasView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetAtlasView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetAtlasView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function NCPetAtlasView_ui:onClickBtnPetList(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnPetList", pSender, event)
end

function NCPetAtlasView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.NightCity.nightPet.NCPetAtlas.NCPetAtlasCell", 1, 6, "NCPetAtlasCell")
end

function NCPetAtlasView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NCPetAtlasView_ui

