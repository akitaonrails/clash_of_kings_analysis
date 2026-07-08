----------------------------
-- Author: Elex
-- Date: 2019-12-11 Wednesday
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
local FestivalLuckyDrawPreview_ui = class("FestivalLuckyDrawPreview_ui")

--#ui propertys


--#function
function FestivalLuckyDrawPreview_ui:create(owner, viewType, paramTable)
	local ret = FestivalLuckyDrawPreview_ui.new()
	CustomUtility:LoadUi("FestivalLuckyDrawPreview.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalLuckyDrawPreview_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "138572")
end

function FestivalLuckyDrawPreview_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalLuckyDrawPreview_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalLuckyDrawPreview_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function FestivalLuckyDrawPreview_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.FestivalActivities.luckyDraw.FestivalLuckyDrawPreCell", 1, 5, "FestivalLuckyDrawPreCell")
end

function FestivalLuckyDrawPreview_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalLuckyDrawPreview_ui

