----------------------------
-- Author: Elex
-- Date: 2022-06-21 Tuesday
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
local EquipRetrofitResult_ui = class("EquipRetrofitResult_ui")

--#ui propertys


--#function
function EquipRetrofitResult_ui:create(owner, viewType, paramTable)
	local ret = EquipRetrofitResult_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("EquipRetrofitResult.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipRetrofitResult_ui:initLang()
	ButtonSmoker:setText(self.m_btnBag, "624875")
end

function EquipRetrofitResult_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipRetrofitResult_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipRetrofitResult_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function EquipRetrofitResult_ui:onClickBag(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBag", pSender, event)
end

return EquipRetrofitResult_ui

