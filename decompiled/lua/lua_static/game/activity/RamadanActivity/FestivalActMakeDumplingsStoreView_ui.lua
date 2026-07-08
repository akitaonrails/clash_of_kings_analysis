----------------------------
-- Author: Elex
-- Date: 2025-10-17 Friday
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
local FestivalActMakeDumplingsStoreView_ui = class("FestivalActMakeDumplingsStoreView_ui")

--#ui propertys


--#function
function FestivalActMakeDumplingsStoreView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActMakeDumplingsStoreView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("FestivalActMakeDumplingsStoreView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActMakeDumplingsStoreView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "681610")
end

function FestivalActMakeDumplingsStoreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActMakeDumplingsStoreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActMakeDumplingsStoreView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

return FestivalActMakeDumplingsStoreView_ui

