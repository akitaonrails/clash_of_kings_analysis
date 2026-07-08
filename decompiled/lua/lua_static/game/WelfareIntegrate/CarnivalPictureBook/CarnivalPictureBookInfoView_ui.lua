----------------------------
-- Author: Elex
-- Date: 2022-11-15 Tuesday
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
local CarnivalPictureBookInfoView_ui = class("CarnivalPictureBookInfoView_ui")

--#ui propertys


--#function
function CarnivalPictureBookInfoView_ui:create(owner, viewType, paramTable)
	local ret = CarnivalPictureBookInfoView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CarnivalPictureBookInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CarnivalPictureBookInfoView_ui:initLang()
end

function CarnivalPictureBookInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CarnivalPictureBookInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CarnivalPictureBookInfoView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return CarnivalPictureBookInfoView_ui

