----------------------------
-- Author: Elex
-- Date: 2022-08-09 Tuesday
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
local MergeServer2022View_ui = class("MergeServer2022View_ui")

--#ui propertys


--#function
function MergeServer2022View_ui:create(owner, viewType, paramTable)
	local ret = MergeServer2022View_ui.new()
	CustomUtility:LoadUi("MergeServer2022View.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MergeServer2022View_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52095503")
	ButtonSmoker:setText(self.m_pageBtn1, "360601")
	ButtonSmoker:setText(self.m_pageBtn2, "360602")
	ButtonSmoker:setText(self.m_pageBtn3, "360603")
end

function MergeServer2022View_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MergeServer2022View_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MergeServer2022View_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function MergeServer2022View_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

function MergeServer2022View_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

function MergeServer2022View_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

return MergeServer2022View_ui

