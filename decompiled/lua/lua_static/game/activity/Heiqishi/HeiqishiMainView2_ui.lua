----------------------------
-- Author: Elex
-- Date: 2026-05-22 Friday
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
local HeiqishiMainView2_ui = class("HeiqishiMainView2_ui")

--#ui propertys


--#function
function HeiqishiMainView2_ui:create(owner, viewType, paramTable)
	local ret = HeiqishiMainView2_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HeiqishiMainView2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeiqishiMainView2_ui:initLang()
	ButtonSmoker:setText(self.m_pageBtn1, "108537")
	ButtonSmoker:setText(self.m_pageBtn2, "150289")
end

function HeiqishiMainView2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeiqishiMainView2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeiqishiMainView2_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

function HeiqishiMainView2_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

return HeiqishiMainView2_ui

