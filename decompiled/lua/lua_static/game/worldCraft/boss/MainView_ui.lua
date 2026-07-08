----------------------------
-- Author: Elex
-- Date: 2020-06-23 Tuesday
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
local MainView_ui = class("MainView_ui")

--#ui propertys


--#function
function MainView_ui:create(owner, viewType, paramTable)
	local ret = MainView_ui.new()
	CustomUtility:DoRes(506, true)
	CustomUtility:LoadUi("WorldCraftBossView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MainView_ui:initLang()
	LabelSmoker:setText(self.m_rankTxt, "45000207")
	LabelSmoker:setText(self.m_rankTxt1, "623009")
	LabelSmoker:setText(self.m_rankTxt3, "182093")
	LabelSmoker:setText(self.m_rankTxt4, "45000209")
	LabelSmoker:setText(self.m_lblAngerTitle, "623040")
	LabelSmoker:setText(self.m_lblAngerDes, "623043")
end

function MainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MainView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function MainView_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function MainView_ui:onClickAttack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAttack", pSender, event)
end

function MainView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

return MainView_ui

