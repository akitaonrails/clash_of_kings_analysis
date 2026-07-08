----------------------------
-- Author: Elex
-- Date: 2023-06-20 Tuesday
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
local AllianceVillageInfoView_ui = class("AllianceVillageInfoView_ui")

--#ui propertys


--#function
function AllianceVillageInfoView_ui:create(owner, viewType, paramTable)
	local ret = AllianceVillageInfoView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AllianceVillageInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceVillageInfoView_ui:initLang()
end

function AllianceVillageInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceVillageInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceVillageInfoView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function AllianceVillageInfoView_ui:onButtonGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonGo", pSender, event)
end

return AllianceVillageInfoView_ui

