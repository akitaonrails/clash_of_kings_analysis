----------------------------
-- Author: Elex
-- Date: 2024-07-03 Wednesday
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
local SkyCityOrnamentNumConfirm_ui = class("SkyCityOrnamentNumConfirm_ui")

--#ui propertys


--#function
function SkyCityOrnamentNumConfirm_ui:create(owner, viewType, paramTable)
	local ret = SkyCityOrnamentNumConfirm_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyCityOrnamentNumConfirm.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityOrnamentNumConfirm_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "52691709")
	ButtonSmoker:setText(self.m_btnComfirm, "105260")
end

function SkyCityOrnamentNumConfirm_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityOrnamentNumConfirm_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityOrnamentNumConfirm_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function SkyCityOrnamentNumConfirm_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function SkyCityOrnamentNumConfirm_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function SkyCityOrnamentNumConfirm_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

return SkyCityOrnamentNumConfirm_ui

