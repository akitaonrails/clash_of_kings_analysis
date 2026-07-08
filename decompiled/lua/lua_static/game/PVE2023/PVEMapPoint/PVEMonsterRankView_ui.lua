----------------------------
-- Author: Elex
-- Date: 2023-08-03 Thursday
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
local PVEMonsterRankView_ui = class("PVEMonsterRankView_ui")

--#ui propertys


--#function
function PVEMonsterRankView_ui:create(owner, viewType, paramTable)
	local ret = PVEMonsterRankView_ui.new()
	CustomUtility:LoadUi("PVEMonsterRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVEMonsterRankView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "45000316")
	LabelSmoker:setText(self.m_lblNoRank, "52630740")
end

function PVEMonsterRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEMonsterRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEMonsterRankView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function PVEMonsterRankView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

return PVEMonsterRankView_ui

