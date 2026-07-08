----------------------------
-- Author: Elex
-- Date: 2022-08-15 Monday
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
local NA_HallView_ui = class("NA_HallView_ui")

--#ui propertys


--#function
function NA_HallView_ui:create(owner, viewType, paramTable)
	local ret = NA_HallView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NA_HallView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NA_HallView_ui:initLang()
end

function NA_HallView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NA_HallView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NA_HallView_ui:onClickBtnShop(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnShop", pSender, event)
end

function NA_HallView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function NA_HallView_ui:onClickBtnGame1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGame1", pSender, event)
end

function NA_HallView_ui:onClickBtnGame2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGame2", pSender, event)
end

return NA_HallView_ui

