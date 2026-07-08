----------------------------
-- Author: Elex
-- Date: 2019-09-24 Tuesday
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
local FlopCardView_ui = class("FlopCardView_ui")

--#ui propertys


--#function
function FlopCardView_ui:create(owner, viewType, paramTable)
	local ret = FlopCardView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("FlopCardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FlopCardView_ui:initLang()
end

function FlopCardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FlopCardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FlopCardView_ui:onAskClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAskClick", pSender, event)
end

function FlopCardView_ui:onFlopAllClick(pSender, event)
	if utils.delayClickBtn(pSender,1) then
		return
	end
	ButtonSmoker:forwardFunction(self, "onFlopAllClick", pSender, event)
end

function FlopCardView_ui:onStartClick(pSender, event)
	if utils.delayClickBtn(pSender,1) then
		return
	end
	ButtonSmoker:forwardFunction(self, "onStartClick", pSender, event)
end

function FlopCardView_ui:onNoUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNoUseClick", pSender, event)
end

function FlopCardView_ui:onPlayClick(pSender, event)
	if utils.delayClickBtn(pSender,1) then
		return
	end
	ButtonSmoker:forwardFunction(self, "onPlayClick", pSender, event)
end

function FlopCardView_ui:onViewClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onViewClick", pSender, event)
end

function FlopCardView_ui:onToggleTxt(pSender, event)
	ButtonSmoker:forwardFunction(self, "onToggleTxt", pSender, event)
end

function FlopCardView_ui:onClickCehckBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCehckBox", pSender, event)
end

function FlopCardView_ui:onTouchBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTouchBtn", pSender, event)
end

return FlopCardView_ui

