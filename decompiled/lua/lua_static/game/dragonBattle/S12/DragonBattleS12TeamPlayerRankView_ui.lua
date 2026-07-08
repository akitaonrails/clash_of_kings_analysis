----------------------------
-- Author: Elex
-- Date: 2024-11-07 Thursday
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
local DragonBattleS12TeamPlayerRankView_ui = class("DragonBattleS12TeamPlayerRankView_ui")

--#ui propertys


--#function
function DragonBattleS12TeamPlayerRankView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS12TeamPlayerRankView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS12TeamPlayerRankView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS12TeamPlayerRankView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52665910")
	LabelSmoker:setText(self.m_pLabelTTF521, "170008")
	LabelSmoker:setText(self.m_pLabelTTF522, "52661095")
	LabelSmoker:setText(self.m_pLabelTTF523, "52665912")
	LabelSmoker:setText(self.m_pLabelTTF524, "52665928")
	LabelSmoker:setText(self.m_pLabelTTF525, "140096")
	LabelSmoker:setText(self.m_lbTip, "52665698")
	MarqueeSmoker:setText(self.m_lbCurTurn, "52665911")
	MarqueeSmoker:setText(self.m_nameTxt, "52665910")
end

function DragonBattleS12TeamPlayerRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS12TeamPlayerRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS12TeamPlayerRankView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function DragonBattleS12TeamPlayerRankView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

return DragonBattleS12TeamPlayerRankView_ui

