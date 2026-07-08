----------------------------
-- Author: Elex
-- Date: 2017-05-04 20:15:27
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
local Activity_GoldCoinCarnival_ui = class("Activity_GoldCoinCarnival_ui")

--#ui propertys


--#function
function Activity_GoldCoinCarnival_ui:create(owner, viewType)
	local ret = Activity_GoldCoinCarnival_ui.new()
	CustomUtility:LoadUi("Activity_GoldCoinCarnival.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Activity_GoldCoinCarnival_ui:initLang()
end

function Activity_GoldCoinCarnival_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Activity_GoldCoinCarnival_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Activity_GoldCoinCarnival_ui:onGoTowardBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoTowardBtn", pSender, event)
end

function Activity_GoldCoinCarnival_ui:onClickShared(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShared", pSender, event)
end

function Activity_GoldCoinCarnival_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

return Activity_GoldCoinCarnival_ui

