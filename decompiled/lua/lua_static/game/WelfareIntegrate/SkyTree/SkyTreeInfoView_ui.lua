----------------------------
-- Author: Elex
-- Date: 2024-05-07 Tuesday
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
local SkyTreeInfoView_ui = class("SkyTreeInfoView_ui")

--#ui propertys


--#function
function SkyTreeInfoView_ui:create(owner, viewType, paramTable)
	local ret = SkyTreeInfoView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyTreeInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyTreeInfoView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "52666704")
	LabelSmoker:setText(self.m_lbBtn, "110031")
end

function SkyTreeInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyTreeInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyTreeInfoView_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

function SkyTreeInfoView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return SkyTreeInfoView_ui

