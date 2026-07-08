----------------------------
-- Author: Elex
-- Date: 2022-03-02 Wednesday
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
local BlindBoxResultView_ui = class("BlindBoxResultView_ui")

--#ui propertys


--#function
function BlindBoxResultView_ui:create(owner, viewType, paramTable)
	local ret = BlindBoxResultView_ui.new()
	CustomUtility:LoadUi("BlindBoxResultView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BlindBoxResultView_ui:initLang()
	LabelSmoker:setText(self.m_lb2, "9461766")
	LabelSmoker:setText(self.m_lb1, "9461745")
end

function BlindBoxResultView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BlindBoxResultView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BlindBoxResultView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function BlindBoxResultView_ui:onClickBtnAgain(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAgain", pSender, event)
end

function BlindBoxResultView_ui:onClickAtlas(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAtlas", pSender, event)
end

function BlindBoxResultView_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function BlindBoxResultView_ui:onClickBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBox", pSender, event)
end

return BlindBoxResultView_ui

