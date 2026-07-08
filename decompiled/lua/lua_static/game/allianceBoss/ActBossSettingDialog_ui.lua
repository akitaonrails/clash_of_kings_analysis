----------------------------
-- Author: Elex
-- Date: 2022-05-24 Tuesday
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
local ActBossSettingDialog_ui = class("ActBossSettingDialog_ui")

--#ui propertys


--#function
function ActBossSettingDialog_ui:create(owner, viewType, paramTable)
	local ret = ActBossSettingDialog_ui.new()
	CustomUtility:LoadUi("ActBossSettingDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActBossSettingDialog_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "5603101")
	LabelSmoker:setText(self.m_labelTitle1, "5603102")
	LabelSmoker:setText(self.m_labelTitle2, "5603103")
	LabelSmoker:setText(self.m_labelCD, "5603105")
	LabelSmoker:setText(self.m_labelDesc, "5603106")
	LabelSmoker:setText(self.m_labelTitle3, "52228021")
	LabelSmoker:setText(self.m_labelTitle4, "360097")
	ButtonSmoker:setText(self.m_btnSave, "115035")
end

function ActBossSettingDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActBossSettingDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActBossSettingDialog_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function ActBossSettingDialog_ui:onClickBtnSave(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSave", pSender, event)
end

return ActBossSettingDialog_ui

