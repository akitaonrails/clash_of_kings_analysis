----------------------------
-- Author: Elex
-- Date: 2019-07-24 Wednesday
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
local InRacingView_ui = class("InRacingView_ui")

--#ui propertys


--#function
function InRacingView_ui:create(owner, viewType, paramTable)
	local ret = InRacingView_ui.new()
	CustomUtility:LoadUi("InRacingView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function InRacingView_ui:initLang()
	LabelSmoker:setText(self.m_sTitle1, "221100")
	LabelSmoker:setText(self.m_sTitle2, "221101")
	LabelSmoker:setText(self.m_sTitle3, "221102")
end

function InRacingView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function InRacingView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function InRacingView_ui:onCleanup()
	NodeSmoker:forwardFunction(self, "onCleanup")
end


function InRacingView_ui:onBottomBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBottomBtn1", pSender, event)
end

function InRacingView_ui:onBottomBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBottomBtn2", pSender, event)
end

function InRacingView_ui:onBottomBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBottomBtn3", pSender, event)
end

function InRacingView_ui:onClickSkill(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSkill", pSender, event)
end

function InRacingView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

return InRacingView_ui

