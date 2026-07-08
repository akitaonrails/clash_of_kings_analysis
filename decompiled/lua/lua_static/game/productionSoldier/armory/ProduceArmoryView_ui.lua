----------------------------
-- Author: Elex
-- Date: 2019-10-16 Wednesday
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
local ProduceArmoryView_ui = class("ProduceArmoryView_ui")

--#ui propertys


--#function
function ProduceArmoryView_ui:create(owner, viewType, paramTable)
	local ret = ProduceArmoryView_ui.new()
	CustomUtility:LoadUi("ProduceArmoryView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ProduceArmoryView_ui:initLang()
	LabelSmoker:setText(self.m_cdBtnTxt, "104903")
end

function ProduceArmoryView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ProduceArmoryView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ProduceArmoryView_ui:onClickBuffBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuffBtn", pSender, event)
end

function ProduceArmoryView_ui:onReduceClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReduceClick", pSender, event)
end

function ProduceArmoryView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function ProduceArmoryView_ui:onUseAddEftClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseAddEftClick", pSender, event)
end

function ProduceArmoryView_ui:onClearCDClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClearCDClick", pSender, event)
end

function ProduceArmoryView_ui:onImmediateBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onImmediateBtnClick", pSender, event)
end

function ProduceArmoryView_ui:onTrainBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTrainBtnClick", pSender, event)
end

return ProduceArmoryView_ui

