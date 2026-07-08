----------------------------
-- Author: Elex
-- Date: 2023-06-01 Thursday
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
local PVEHospitalHealing_ui = class("PVEHospitalHealing_ui")

--#ui propertys


--#function
function PVEHospitalHealing_ui:create(owner, viewType, paramTable)
	local ret = PVEHospitalHealing_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PVEHospitalHealing.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function PVEHospitalHealing_ui:initLang()
end

function PVEHospitalHealing_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEHospitalHealing_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEHospitalHealing_ui:onConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onConfirm", pSender, event)
end

function PVEHospitalHealing_ui:onCancelHeal(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelHeal", pSender, event)
end

function PVEHospitalHealing_ui:initTableView()
	TableViewSmoker:createView(self, "m_headList", "game.PVE2023.PVETeamCell", 0, 10, "PVETeamCell")
end

function PVEHospitalHealing_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return PVEHospitalHealing_ui

