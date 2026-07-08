----------------------------
-- Author: Elex
-- Date: 2021-08-18 Wednesday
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
local CivFortress2MainView_ui = class("CivFortress2MainView_ui")

--#ui propertys


--#function
function CivFortress2MainView_ui:create(owner, viewType, paramTable)
	local ret = CivFortress2MainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:DoRes(22, true)
	CustomUtility:LoadUi("CivFortress2MainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivFortress2MainView_ui:initLang()
end

function CivFortress2MainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivFortress2MainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivFortress2MainView_ui:onClickBtnDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDetail", pSender, event)
end

function CivFortress2MainView_ui:onClickBtnGather(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGather", pSender, event)
end

function CivFortress2MainView_ui:onClickBtnAd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAd", pSender, event)
end

function CivFortress2MainView_ui:onClickBtnHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnHelp", pSender, event)
end

function CivFortress2MainView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return CivFortress2MainView_ui

