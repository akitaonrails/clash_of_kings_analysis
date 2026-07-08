----------------------------
-- Author: Elex
-- Date: 2026-05-25 Monday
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
local NeuralActivityArmsView_ui = class("NeuralActivityArmsView_ui")

--#ui propertys


--#function
function NeuralActivityArmsView_ui:create(owner, viewType, paramTable)
	local ret = NeuralActivityArmsView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NeuralActivityArmsView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NeuralActivityArmsView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
	LabelSmoker:setText(self.m_pLabelRank1, "52793111")
	LabelSmoker:setText(self.m_pLabelRank2, "52793112")
	LabelSmoker:setText(self.m_pLabelRank3, "52793111")
	LabelSmoker:setText(self.m_pLabelRank4, "52793111")
end

function NeuralActivityArmsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NeuralActivityArmsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NeuralActivityArmsView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function NeuralActivityArmsView_ui:onTypeBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTypeBtn1Click", pSender, event)
end

function NeuralActivityArmsView_ui:onTypeBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTypeBtn2Click", pSender, event)
end

function NeuralActivityArmsView_ui:onTypeBtn4Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTypeBtn4Click", pSender, event)
end

function NeuralActivityArmsView_ui:onTypeBtn3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTypeBtn3Click", pSender, event)
end

return NeuralActivityArmsView_ui

