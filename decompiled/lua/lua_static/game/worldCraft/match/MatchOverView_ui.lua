----------------------------
-- Author: Elex
-- Date: 2021-05-27 Thursday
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
local MatchOverView_ui = class("MatchOverView_ui")

--#ui propertys


--#function
function MatchOverView_ui:create(owner, viewType, paramTable)
	local ret = MatchOverView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(513, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftMatchOverView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MatchOverView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "45000239")
	LabelSmoker:setText(self.m_pLabelTTF85, "681452")
	LabelSmoker:setText(self.m_pLabelTTF88, "138082")
	LabelSmoker:setText(self.m_uText1, "45000239")
	LabelSmoker:setText(self.m_text3, "182174")
	LabelSmoker:setText(self.m_lblCourseTitle, "138082")
	LabelSmoker:setText(self.m_uText1, "45000239")
	LabelSmoker:setText(self.m_text3, "182174")
	LabelSmoker:setText(self.m_lblTips, "690105")
	ButtonSmoker:setText(self.m_rankBtn, "690099")
	ButtonSmoker:setText(self.m_ruleBtn, "138294")
	ButtonSmoker:setText(self.m_rwdBtn, "301149")
	ButtonSmoker:setText(self.m_eventBtn, "10200465")
	ButtonSmoker:setText(self.m_infoBtn, "690107")
	ButtonSmoker:setText(self.m_enterBtn, "140013")
	ButtonSmoker:setText(self.m_dispatchBtn, "45000822")
end

function MatchOverView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MatchOverView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MatchOverView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function MatchOverView_ui:onClickRwd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRwd", pSender, event)
end

function MatchOverView_ui:onClickRule(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRule", pSender, event)
end

function MatchOverView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

function MatchOverView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

function MatchOverView_ui:onClickRelate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRelate", pSender, event)
end

function MatchOverView_ui:onClickRelate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRelate", pSender, event)
end

function MatchOverView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

function MatchOverView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

function MatchOverView_ui:onClickMainLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMainLeft", pSender, event)
end

function MatchOverView_ui:onClickMainRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMainRight", pSender, event)
end

function MatchOverView_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function MatchOverView_ui:onClickRule(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRule", pSender, event)
end

function MatchOverView_ui:onClickRwd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRwd", pSender, event)
end

function MatchOverView_ui:onClickEvent(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEvent", pSender, event)
end

function MatchOverView_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

function MatchOverView_ui:onClickEnter(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEnter", pSender, event)
end

function MatchOverView_ui:onClickDispatch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDispatch", pSender, event)
end

return MatchOverView_ui

