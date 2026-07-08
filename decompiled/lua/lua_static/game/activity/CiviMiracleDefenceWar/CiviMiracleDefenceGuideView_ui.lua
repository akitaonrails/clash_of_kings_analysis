----------------------------
-- Author: Elex
-- Date: 2020-05-27 Wednesday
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
local CiviMiracleDefenceGuideView_ui = class("CiviMiracleDefenceGuideView_ui")

--#ui propertys


--#function
function CiviMiracleDefenceGuideView_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleDefenceGuideView_ui.new()
	CustomUtility:DoRes(200, true)
	CustomUtility:DoRes(202, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CiviMiracleDefenceGuideView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CiviMiracleDefenceGuideView_ui:initLang()
	LabelSmoker:setText(self.m_Title, "10300056")
	LabelSmoker:setText(self.m_pLabelTTF54, "10300073")
	LabelSmoker:setText(self.m_buTxt, "164439")
	LabelSmoker:setText(self.m_qiTxt, "2000402")
	LabelSmoker:setText(self.m_yuanchengTxt, "10300070")
	LabelSmoker:setText(self.m_cheTxt, "2000404")
	LabelSmoker:setText(self.m_gongTxt, "2000403")
	LabelSmoker:setText(self.m_jinzhanTxt, "164440")
	LabelSmoker:setText(self.m_tipsLabel, "10300058")
	LabelSmoker:setText(self.m_pLabelTTF55, "10300074")
end

function CiviMiracleDefenceGuideView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleDefenceGuideView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CiviMiracleDefenceGuideView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return CiviMiracleDefenceGuideView_ui

