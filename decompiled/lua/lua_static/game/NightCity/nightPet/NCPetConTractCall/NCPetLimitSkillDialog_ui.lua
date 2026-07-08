----------------------------
-- Author: Elex
-- Date: 2021-12-10 Friday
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
local NCPetLimitSkillDialog_ui = class("NCPetLimitSkillDialog_ui")

--#ui propertys


--#function
function NCPetLimitSkillDialog_ui:create(owner, viewType, paramTable)
	local ret = NCPetLimitSkillDialog_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NCPetLimitSkillDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NCPetLimitSkillDialog_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "102539")
	ButtonSmoker:setText(self.m_btn1, "9400630")
end

function NCPetLimitSkillDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetLimitSkillDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetLimitSkillDialog_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function NCPetLimitSkillDialog_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function NCPetLimitSkillDialog_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "untitled.AASample_ui", 1, 3, "NCPetConTractLimitSkill")
end

function NCPetLimitSkillDialog_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NCPetLimitSkillDialog_ui

