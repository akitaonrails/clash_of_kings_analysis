--[[
Author: zhaibin
Date: 2021-09-06 10:34:10
LastEditTime: 2021-09-06 10:36:11
LastEditors: zhaibin
Description: 
--]]
local OptionalWeekCardItemType2Cell = class("OptionalWeekCardItemType2Cell", cc.TableViewCell)
function OptionalWeekCardItemType2Cell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"OptionalWeekCardItemType2Cell.ccbi",0,nil,true)
    self:getMgrIns():getRefreshViewEvent():add(self.refreshView, self)
    self:initCell()
end

function OptionalWeekCardItemType2Cell:initCell()
    local itemprefab = Drequire("game.activity.OptionalWeeklyCard.OptionalWeekCardItemPrefab")
    local itemNode = itemprefab.new()
    self.ui["m_item" .. 1]:addChild(itemNode)
    itemNode:setPosition(0, 0)
    self.m_item = itemNode
end


function OptionalWeekCardItemType2Cell:refreshCell(ntype, idx)
    self.m_idx = ntype
    self.ui["m_pbar2"]:setVisible(ntype == 2)
    self.ui["m_pbar3"]:setVisible(ntype == 3)
    self.m_item:setItemTypeAndIndex(ntype, idx + 1)
    local curLibaoIndex = self:getMgrIns():getCurrBuyLibaoIndex()
    self.ui.m_plocked:setVisible(false)
    if curLibaoIndex == 1 then        
        self.ui.m_plocked:setVisible(true)
    end
    if curLibaoIndex == 2 then
        self.ui.m_plocked:setVisible(ntype == 3)
    end
end


function OptionalWeekCardItemType2Cell:onCleanup()
    self:getMgrIns():getRefreshViewEvent():remove(self.refreshView,self)
end


function OptionalWeekCardItemType2Cell:refreshView()
    local curLibaoIndex = self:getMgrIns():getCurrBuyLibaoIndex()
    self.ui.m_plocked:setVisible(false)
    if curLibaoIndex == 1 then        
        self.ui.m_plocked:setVisible(true)
    end
    if curLibaoIndex == 2 then
        self.ui.m_plocked:setVisible(self.m_idx == 3)
    end
end


function OptionalWeekCardItemType2Cell:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.OptionalWeeklyCard.OptionalWeeklyCardMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end



return OptionalWeekCardItemType2Cell
