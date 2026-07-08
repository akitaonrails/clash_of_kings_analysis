----------------------------
-- Author: Elex
-- Date: 2024-06-19 Wednesday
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
local BlindBoxResultNewView_ui = class("BlindBoxResultNewView_ui")

--#ui propertys


--#function
function BlindBoxResultNewView_ui:create(owner, viewType, paramTable)
	local ret = BlindBoxResultNewView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BlindBoxResultNewView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BlindBoxResultNewView_ui:initLang()
	LabelSmoker:setText(self.m_lb2, "9461766")
	LabelSmoker:setText(self.m_lb1, "9461745")
end

function BlindBoxResultNewView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BlindBoxResultNewView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BlindBoxResultNewView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function BlindBoxResultNewView_ui:onClickBtnAgain(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAgain", pSender, event)
end

function BlindBoxResultNewView_ui:onClickAtlas(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAtlas", pSender, event)
end

function BlindBoxResultNewView_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function BlindBoxResultNewView_ui:onClickBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBox", pSender, event)
end

return BlindBoxResultNewView_ui

