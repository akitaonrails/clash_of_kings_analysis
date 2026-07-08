----------------------------
-- Author: Elex
-- Date: 2019-05-06 Monday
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
local COSMainView_ui = class("COSMainView_ui")

--#ui propertys


--#function
function COSMainView_ui:create(owner, viewType, paramTable)
	local ret = COSMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("COSMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function COSMainView_ui:initLang()
	LabelSmoker:setText(self.m_tipsLabel22, "182162")
	LabelSmoker:setText(self.m_tipsLabel, "182161")
	LabelSmoker:setText(self.m_rankGlobal, "182079")
	LabelSmoker:setText(self.m_labelPower, "182081")
	LabelSmoker:setText(self.m_pLabelTTF96, "182107")
	LabelSmoker:setText(self.m_leftBtnLabel1, "138027")
	LabelSmoker:setText(self.m_rightBtnLabel1, "138026")
	LabelSmoker:setText(self.m_leftBtnLabel, "182074")
	LabelSmoker:setText(self.m_midBtnLabel, "140459")
	LabelSmoker:setText(self.m_rightBtnLabel, "140460")
	LabelSmoker:setText(self.m_titleTxt, "182160")
end

function COSMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function COSMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function COSMainView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function COSMainView_ui:onClickCountry(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCountry", pSender, event)
end

function COSMainView_ui:onClickBtnPlayer(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnPlayer", pSender, event)
end

function COSMainView_ui:onClickBtnActive(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnActive", pSender, event)
end

function COSMainView_ui:onClickBtnALL(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnALL", pSender, event)
end

function COSMainView_ui:onClickBtnLocal(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLocal", pSender, event)
end

return COSMainView_ui

