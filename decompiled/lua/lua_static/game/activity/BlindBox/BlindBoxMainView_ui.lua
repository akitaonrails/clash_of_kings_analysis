----------------------------
-- Author: Elex
-- Date: 2024-05-10 Friday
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
local BlindBoxMainView_ui = class("BlindBoxMainView_ui")

--#ui propertys


--#function
function BlindBoxMainView_ui:create(owner, viewType, paramTable)
	local ret = BlindBoxMainView_ui.new()
	CustomUtility:LoadUi("BlindBoxMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BlindBoxMainView_ui:initLang()
	LabelSmoker:setText(self.m_lb2, "9461744")
	LabelSmoker:setText(self.m_lb5, "9461744")
	LabelSmoker:setText(self.m_lb1, "9461743")
end

function BlindBoxMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BlindBoxMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BlindBoxMainView_ui:onPreviewClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPreviewClick", pSender, event)
end

function BlindBoxMainView_ui:onClickAddTicket(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddTicket", pSender, event)
end

function BlindBoxMainView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function BlindBoxMainView_ui:onClickAllOpen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAllOpen", pSender, event)
end

function BlindBoxMainView_ui:onClickAtlas(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAtlas", pSender, event)
end

function BlindBoxMainView_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

return BlindBoxMainView_ui

