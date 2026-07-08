----------------------------
-- Author: Elex
-- Date: 2024-06-19 Wednesday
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
local SBFPersonScoreDetail_ui = class("SBFPersonScoreDetail_ui")

--#ui propertys


--#function
function SBFPersonScoreDetail_ui:create(owner, viewType, paramTable)
	local ret = SBFPersonScoreDetail_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFPersonScoreDetail.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFPersonScoreDetail_ui:initLang()
end

function SBFPersonScoreDetail_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFPersonScoreDetail_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFPersonScoreDetail_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return SBFPersonScoreDetail_ui

