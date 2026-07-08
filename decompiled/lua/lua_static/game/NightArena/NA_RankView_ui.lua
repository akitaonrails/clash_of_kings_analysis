----------------------------
-- Author: Elex
-- Date: 2022-02-23 Wednesday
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
local NA_RankView_ui = class("NA_RankView_ui")

--#ui propertys


--#function
function NA_RankView_ui:create(owner, viewType, paramTable)
	local ret = NA_RankView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NA_RankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NA_RankView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF112, "52045332")
	LabelSmoker:setText(self.m_rankText, "105557")
	LabelSmoker:setText(self.m_rankText2, "133114")
	LabelSmoker:setText(self.m_rankText3, "52376368")
	LabelSmoker:setText(self.m_noDataText, "138130")
	ButtonSmoker:setText(self.m_btnExit, "138341")
	MarqueeSmoker:setText(self.m_titleLbl, "52045329")
end

function NA_RankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NA_RankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NA_RankView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function NA_RankView_ui:onClickBtnExit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnExit", pSender, event)
end

return NA_RankView_ui

