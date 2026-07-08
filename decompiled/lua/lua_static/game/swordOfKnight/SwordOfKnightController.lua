--[[
Description: 骑士之剑数据控制类
Author: HanXiaoQiang
Date: 2020-08-11 15:00:45
LastEditTime: 2020-09-15 10:25:47
LastEditors: HanXiaoQiang
--]]

local SwordOfKnightController = class("SwordOfKnightController")
SwordOfKnightController.__index = nil
local CONST_DATA = Drequire("game.swordOfKnight.models.SwordOfKnightConstData")
local _instance = nil

function SwordOfKnightController.getInstance()
    if _instance == nil then
        _instance = SwordOfKnightController.new()
        _instance:init()
    end
    return _instance
end

function SwordOfKnightController:purge(  )
    _instance = nil
end

function SwordOfKnightController:ctor()
    
end

function SwordOfKnightController:init( ... )
    local SwordOfKnightModel = require("game.swordOfKnight.models.SwordOfKnightModel")
    local SOKCmd = require('game.swordOfKnight.models.SwordOfKnightCmd')
    self.sokModel = SwordOfKnightModel:create()
    self.sokCmd = SOKCmd:create()

    self.sokSSelectIdx = nil --石中剑选择界面下标
end

function SwordOfKnightController:getSOKModel(  )
    return self.sokModel
end

function SwordOfKnightController:getSOKCmd(  )
    return self.sokCmd
end

function SwordOfKnightController:parseServerConfig( dataConfig )
    -- 服务器配置
    if dataConfig then
        dataConfig = tolua.cast(dataConfig, "CCDictionary")
        local item = dataConfig:objectForKey("sword_heart_in_stone")
        if item then
            self.sokModel:parseServerConfig(dictToLuaTable(item))
        end
    end
end

--处理c++调用
function SwordOfKnightController:fireEventRef(key, dict)
    if key == nil then
        return
    end
    if key == "generalPanel" then
        --功能未开启直接返回
        if not self:checkIsOpenByType() then
            return
        end
        local m_nodeCrownNew = dict:objectForKey("m_nodeCrownNew")
        local m_knightSwordNode = dict:objectForKey("m_knightSwordNode")
        local node = Drequire("game.swordOfKnight.GeneralPanelNode").new()
        if node and m_nodeCrownNew and m_knightSwordNode then
            m_knightSwordNode = tolua.cast(m_knightSwordNode, "cc.Node")
            m_knightSwordNode:removeAllChildren()
            m_knightSwordNode:addChild(node)
            m_nodeCrownNew = tolua.cast(m_nodeCrownNew, "cc.Node")
            local nodeWidth = node:getContentSize().height
            m_nodeCrownNew:setPositionY(m_nodeCrownNew:getPositionY() - nodeWidth)
            --调整m_scrollContainer尺寸
            local m_scrollContainer = dict:objectForKey("m_scrollContainer")            
            if m_scrollContainer then
                local oldSize = m_scrollContainer:getContentSize()
                m_scrollContainer:setContentSize(CCSize(oldSize.width, oldSize.height + nodeWidth))
            end
        end
    end
end

--判断石中剑/湖中剑是否开启 type nil/1 石中剑 2/湖中剑
function SwordOfKnightController:checkIsOpenByType(type)
    --开关
    local open = isFunOpenByKey('sword_of_knight')
    if type == 2 then
        open = open and isFunOpenByKey('sword_of_lake_goddess')
    end
    return open
end

function SwordOfKnightController:checkKnightLevel(  )
    -- 检查骑士等级
    --骑士等级（大等级、子等级）
    local _ctl = require("game.knightActivity.knightLevel.KnightActLevelController"):getInstance()
    local level = _ctl:getRankLevel()
    local subLevel = _ctl:getRankSubLevel()
    local needLevel, needSubLevel = self.sokModel:getOpenKnightLevel()
    if level<needLevel or (level==needLevel and subLevel<needSubLevel) then
        --180074=未达到条件
        LuaController:flyHint("", "", getLang('180074'))
    end
    return true
end

--idnex nil/1 打开石中剑 2打开湖中剑
function SwordOfKnightController:openMainView(index)
    if not self:checkKnightLevel() then
        return
    end

    local view = Drequire("game.swordOfKnight.main.SwordOfKnightMainView").new(index)
    if view then
        PopupViewController:addPopupInView(view)
    end
end

--打开背包界面
function SwordOfKnightController:openBagView()
    local view = Drequire("game.swordOfKnight.bag.SwordPartBagView"):create()
    if view then
        PopupViewController:addPopupInView(view)
    end
end

return SwordOfKnightController