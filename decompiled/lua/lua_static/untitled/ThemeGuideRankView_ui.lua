----------------------------
-- Author: Elex
-- Date: 2022-12-20 Tuesday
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
local ThemeGuideRankView_ui = class("ThemeGuideRankView_ui")

--#ui propertys


--#function
function ThemeGuideRankView_ui:create(owner, viewType, paramTable)
	local ret = ThemeGuideRankView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ThemeGuideRankView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ThemeGuideRankView_ui:initLang()
	ButtonSmoker:setText(self.m_btn1, "684599")
	ButtonSmoker:setText(self.m_btn2, "684598")
	ButtonSmoker:setText(self.m_btn3, "684597")
end

function ThemeGuideRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ThemeGuideRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ThemeGuideRankView_ui:onClickButton1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickButton1", pSender, event)
end

function ThemeGuideRankView_ui:onClickButton2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickButton2", pSender, event)
end

function ThemeGuideRankView_ui:onClickButton3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickButton3", pSender, event)
end

return ThemeGuideRankView_ui

