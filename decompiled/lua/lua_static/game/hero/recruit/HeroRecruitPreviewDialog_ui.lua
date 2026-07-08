----------------------------
-- Author: Elex
-- Date: 2021-05-19 Wednesday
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
local HeroRecruitPreviewDialog_ui = class("HeroRecruitPreviewDialog_ui")

--#ui propertys


--#function
function HeroRecruitPreviewDialog_ui:create(owner, viewType, paramTable)
	local ret = HeroRecruitPreviewDialog_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroRecruitPreviewDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HeroRecruitPreviewDialog_ui:initLang()
end

function HeroRecruitPreviewDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroRecruitPreviewDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroRecruitPreviewDialog_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function HeroRecruitPreviewDialog_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.hero.recruit.HeroRecruitPreviewCell", 1, 3, "HeroRecruitPreviewCell")
end

function HeroRecruitPreviewDialog_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeroRecruitPreviewDialog_ui

