----------------------------
-- Author: Elex
-- Date: 2025-04-02 Wednesday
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
local EquipRetrofitAttribute_v2025_ui = class("EquipRetrofitAttribute_v2025_ui")

--#ui propertys


--#function
function EquipRetrofitAttribute_v2025_ui:create(owner, viewType, paramTable)
	local ret = EquipRetrofitAttribute_v2025_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("EquipRetrofitAttribute_v2025.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipRetrofitAttribute_v2025_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52376248")
end

function EquipRetrofitAttribute_v2025_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipRetrofitAttribute_v2025_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipRetrofitAttribute_v2025_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function EquipRetrofitAttribute_v2025_ui:onClickRules(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRules", pSender, event)
end

return EquipRetrofitAttribute_v2025_ui

