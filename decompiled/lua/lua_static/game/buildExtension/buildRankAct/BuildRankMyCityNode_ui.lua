----------------------------
-- Author: Elex
-- Date: 2019-07-26 Friday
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
local BuildRankMyCityNode_ui = class("BuildRankMyCityNode_ui")

--#ui propertys


--#function
function BuildRankMyCityNode_ui:create(owner, viewType, paramTable)
	local ret = BuildRankMyCityNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BuildRankMyCityNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BuildRankMyCityNode_ui:initLang()
	LabelSmoker:setText(self.m_rank, "221103")
	LabelSmoker:setText(self.m_heroRecruitPoints, "660006")
	LabelSmoker:setText(self.m_colorTitle1_1, "195009")
	LabelSmoker:setText(self.m_colorTitle1_2, "195010")
	LabelSmoker:setText(self.m_colorTitle1_3, "195011")
	LabelSmoker:setText(self.m_colorTitle1_4, "195012")
	LabelSmoker:setText(self.m_colorTitle1_5, "195013")
	LabelSmoker:setText(self.m_colorTitle1_6, "195014")
	LabelSmoker:setText(self.m_pLabelTTF93, "195007")
	LabelSmoker:setText(self.m_colorTitle2_1, "195015")
	LabelSmoker:setText(self.m_colorTitle2_2, "195016")
	LabelSmoker:setText(self.m_colorTitle2_3, "195017")
	LabelSmoker:setText(self.m_colorTitle2_4, "195018")
	LabelSmoker:setText(self.m_colorTitle2_5, "195019")
	LabelSmoker:setText(self.m_colorTitle2_6, "195020")
	LabelSmoker:setText(self.m_pLabelTTF90, "195008")
end

function BuildRankMyCityNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BuildRankMyCityNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return BuildRankMyCityNode_ui

