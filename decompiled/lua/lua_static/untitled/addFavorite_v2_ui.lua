----------------------------
-- Author: Elex
-- Date: 2020-04-01 Wednesday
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
local addFavorite_v2_ui = class("addFavorite_v2_ui")

--#ui propertys


--#function
function addFavorite_v2_ui:create(owner, viewType, paramTable)
	local ret = addFavorite_v2_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("addFavorite_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function addFavorite_v2_ui:initLang()
end

function addFavorite_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function addFavorite_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function addFavorite_v2_ui:keyPressedBtnOk(pSender, event)
	ButtonSmoker:forwardFunction(self, "keyPressedBtnOk", pSender, event)
end

function addFavorite_v2_ui:shareBtnPress(pSender, event)
	ButtonSmoker:forwardFunction(self, "shareBtnPress", pSender, event)
end

return addFavorite_v2_ui

