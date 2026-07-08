----------------------------
-- Author: Elex
-- Date: 2023-12-12 Tuesday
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
local ArkhamResourceCell_ui = class("ArkhamResourceCell_ui")

--#ui propertys


--#function
function ArkhamResourceCell_ui:create(owner, viewType, paramTable)
	local ret = ArkhamResourceCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ArkhamResourceCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ArkhamResourceCell_ui:initLang()
	ButtonSmoker:setText(self.m_pButtonJump, "683890")
end

function ArkhamResourceCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArkhamResourceCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArkhamResourceCell_ui:onClickUseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseBtn", pSender, event)
end

function ArkhamResourceCell_ui:onClickBuyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyBtn", pSender, event)
end

function ArkhamResourceCell_ui:onButtonJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonJump", pSender, event)
end

return ArkhamResourceCell_ui

