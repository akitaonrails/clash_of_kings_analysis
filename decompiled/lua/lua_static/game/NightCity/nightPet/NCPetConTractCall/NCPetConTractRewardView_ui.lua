----------------------------
-- Author: Elex
-- Date: 2021-08-27 Friday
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
local NCPetConTractRewardView_ui = class("NCPetConTractRewardView_ui")

--#ui propertys


--#function
function NCPetConTractRewardView_ui:create(owner, viewType, paramTable)
	local ret = NCPetConTractRewardView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NCPetConTractRewardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NCPetConTractRewardView_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "52237135")
end

function NCPetConTractRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetConTractRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetConTractRewardView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function NCPetConTractRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbTitleBtn", "game.NightCity.nightPet.NCPetConTractCall.NCPetConTractRewardTitle", 0, 4, "NCPetConTractRewardTitle")
	TableViewSmoker:createView(self, "m_tbReward", "game.NightCity.nightPet.NCPetConTractCall.NCPetConTractRewardCell", 1, 5, "NCPetConTractRewardCell")
end

function NCPetConTractRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NCPetConTractRewardView_ui

