----------------------------
-- Author: Elex
-- Date: 2022-03-16 Wednesday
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
local RelicLuckyView_ui = class("RelicLuckyView_ui")

--#ui propertys


--#function
function RelicLuckyView_ui:create(owner, viewType, paramTable)
	local ret = RelicLuckyView_ui.new()
	CustomUtility:LoadUi("RelicLuckyView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RelicLuckyView_ui:initLang()
end

function RelicLuckyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RelicLuckyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RelicLuckyView_ui:onClickBoxFree(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBoxFree", pSender, event)
end

function RelicLuckyView_ui:onClickNormal(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNormal", pSender, event)
end

function RelicLuckyView_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

return RelicLuckyView_ui

