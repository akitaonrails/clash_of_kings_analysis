----------------------------
-- Author: Elex
-- Date: 2025-07-10 Thursday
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
local HeroBPView_ui = class("HeroBPView_ui")

--#ui propertys


--#function
function HeroBPView_ui:create(owner, viewType, paramTable)
	local ret = HeroBPView_ui.new()
	CustomUtility:LoadUi("HeroBPView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HeroBPView_ui:initLang()
	ButtonSmoker:setText(self.m_btnAllRwd, "164205")
end

function HeroBPView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroBPView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroBPView_ui:onClickAllReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAllReward", pSender, event)
end

function HeroBPView_ui:onClickExplore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExplore", pSender, event)
end

function HeroBPView_ui:onClickBtnSkin(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSkin", pSender, event)
end

function HeroBPView_ui:onClickBtnSkin(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSkin", pSender, event)
end

function HeroBPView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbTask", "game.HeroBP.HeroBPTaskCell", 1, 2, "HeroBPTaskCell")
	TableViewSmoker:createView(self, "m_listTableView", "game.HeroBP.HeroBPBtnCell", 0, 2, "HeroBPBtnCell")
end

function HeroBPView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeroBPView_ui

