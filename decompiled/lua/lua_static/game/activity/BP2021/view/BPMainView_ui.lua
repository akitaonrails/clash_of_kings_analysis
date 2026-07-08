----------------------------
-- Author: Elex
-- Date: 2021-12-20 Monday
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
local BPMainView_ui = class("BPMainView_ui")

--#ui propertys


--#function
function BPMainView_ui:create(owner, viewType, paramTable)
	local ret = BPMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BPMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BPMainView_ui:initLang()
	LabelSmoker:setText(self.m_lblTime, "623057")
	ButtonSmoker:setText(self.m_btnAllRwd, "164205")
end

function BPMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BPMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BPMainView_ui:onClickAllReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAllReward", pSender, event)
end

return BPMainView_ui

