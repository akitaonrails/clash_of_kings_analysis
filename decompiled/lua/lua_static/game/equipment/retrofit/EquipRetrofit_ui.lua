----------------------------
-- Author: Elex
-- Date: 2022-06-01 Wednesday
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
local EquipRetrofit_ui = class("EquipRetrofit_ui")

--#ui propertys


--#function
function EquipRetrofit_ui:create(owner, viewType, paramTable)
	local ret = EquipRetrofit_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("EquipRetrofit.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipRetrofit_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52376250")
	ButtonSmoker:setText(self.m_btnPreview, "350172")
	ButtonSmoker:setText(self.m_btnRetrofit, "9710562")
end

function EquipRetrofit_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipRetrofit_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipRetrofit_ui:onClickPreview(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPreview", pSender, event)
end

function EquipRetrofit_ui:onClickRules(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRules", pSender, event)
end

function EquipRetrofit_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function EquipRetrofit_ui:onClickRetrofit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRetrofit", pSender, event)
end

function EquipRetrofit_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return EquipRetrofit_ui

