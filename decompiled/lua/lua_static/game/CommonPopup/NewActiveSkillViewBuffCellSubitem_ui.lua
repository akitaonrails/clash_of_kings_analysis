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
local NewActiveSkillViewBuffCellSubitem_ui = class("NewActiveSkillViewBuffCellSubitem_ui")

--#ui propertys


--#function
function NewActiveSkillViewBuffCellSubitem_ui:create(owner, viewType, paramTable)
	local ret = NewActiveSkillViewBuffCellSubitem_ui.new()
	CustomUtility:LoadUi("ActivSkill_Buff_Cell_Subitem.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewActiveSkillViewBuffCellSubitem_ui:initLang()
end

function NewActiveSkillViewBuffCellSubitem_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewActiveSkillViewBuffCellSubitem_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewActiveSkillViewBuffCellSubitem_ui:onClickUseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseBtn", pSender, event)
end

function NewActiveSkillViewBuffCellSubitem_ui:onClickBuyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyBtn", pSender, event)
end

function NewActiveSkillViewBuffCellSubitem_ui:onClickBuyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyBtn", pSender, event)
end

return NewActiveSkillViewBuffCellSubitem_ui

