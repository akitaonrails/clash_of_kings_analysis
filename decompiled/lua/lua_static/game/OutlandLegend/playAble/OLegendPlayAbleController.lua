---- 异界传奇 玩法主控制类，用于公共信息展示等逻辑，其他内部逻辑走个字的玩法ctl

-- 1.根据地图点击选择 玩法 设置 控制类，并展开 相关ui
-- 2.玩法的公共参数
-- 3.进出玩法相关操作
-- 4.展示玩法

local OLegendPlayAbleController = class("OLegendPlayAbleController")
local _OLegendPlayAbleInstance = nil
-- push.outland.miniGame 推送类型
OLegendPlayAbleController.PlayAbleType = {
    COMMON = 0, --普通玩法
    GHOSTS = 1, --异鬼来袭
    ICE_EXPLORATION = 2,--冰原探索
    ELF_MOONLIGHT = 3,--月光
    ELF_DREAM = 4, -- 梦境
    HIDE_AND_SEEK = 5,--桌迷藏
    ZOMBIES = 6,--防守尸潮
    ELF_MOOR = 7,--精灵-旷野
    ELF_DOME = 8,--精灵-穹顶
    GLACIER_PORT = 9,--冰河口岸
    MONSOON_ISLANDS  = 10,--季风群岛 
    SEARCH_KING = 11,--季风城

}

function OLegendPlayAbleController.getInstance()
    if not _OLegendPlayAbleInstance then
        _OLegendPlayAbleInstance = OLegendPlayAbleController.new()
        _OLegendPlayAbleInstance:init()
    end

    return _OLegendPlayAbleInstance
end

function OLegendPlayAbleController:ctor() 
   
end

function OLegendPlayAbleController:init() 
    self.currPlayingMethod = self.PlayAbleType.COMMON --默认玩法
    self.playAbleModle = require('game.OutlandLegend.playAble.OLegendPlayAbleModule'):create()
end 

function OLegendPlayAbleController:getPlayAbleModle()
    return self.playAbleModle
end

function OLegendPlayAbleController:setPlayingMethod(type)
    self.currPlayingMethod = type
end 
--得到玩法控制
function OLegendPlayAbleController:getPlayingMethodCtl()
    
    if self.currPlayingMethod == self.PlayAbleType.COMMON  then
        return  require("game.OutlandLegend.playAble.Common.OLegendComPlayController").getInstance()
    elseif  self.currPlayingMethod == self.PlayAbleType.GHOSTS  then
        return  require("game.OutlandLegend.playAble.Ghosts.OLegendGhostsController").getInstance()
    elseif  self.currPlayingMethod == self.PlayAbleType.ICE_EXPLORATION  then
        return  require("game.OutlandLegend.playAble.Ice.OLegendIceController").getInstance()
    elseif  self.currPlayingMethod == self.PlayAbleType.ELF_MOONLIGHT  then
        return require("game.OutlandLegend.playAble.ElfMoon.OLegendElfMoonController").getInstance()
    elseif  self.currPlayingMethod == self.PlayAbleType.ELF_DREAM  then
        return require("game.OutlandLegend.playAble.ElfDream.OLegendElfDreamController").getInstance()
    elseif  self.currPlayingMethod == self.PlayAbleType.HIDE_AND_SEEK  then
        return require("game.OutlandLegend.playAble.Hide.OLegendHideController").getInstance()
    elseif  self.currPlayingMethod == self.PlayAbleType.ZOMBIES  then
        return require("game.OutlandLegend.playAble.Zombies.OLegendZombiesController").getInstance()
    elseif  self.currPlayingMethod == self.PlayAbleType.ELF_MOOR  then
        return require("game.OutlandLegend.playAble.ElfMoor.OLegendElfMoorController").getInstance()
    elseif  self.currPlayingMethod == self.PlayAbleType.ELF_DOME  then
        return require("game.OutlandLegend.playAble.ElfDome.OLegendElfDomeController").getInstance()
    elseif  self.currPlayingMethod == self.PlayAbleType.GLACIER_PORT  then
        return require("game.OutlandLegend.playAble.GlacierPort.OLegendGlacierPortController").getInstance()
    elseif  self.currPlayingMethod == self.PlayAbleType.MONSOON_ISLANDS  then
        return require("game.OutlandLegend.playAble.Islands.OLegendIslandsController").getInstance()
    elseif  self.currPlayingMethod == self.PlayAbleType.SEARCH_KING  then
        return require("game.OutlandLegend.playAble.Common.OLegendComPlayController").getInstance()
    end 
end 

--或者玩法相关ui 
function OLegendPlayAbleController:getPlayingMethodView(parmas)
   return  self:getPlayingMethodCtl():getMainView(parmas)
end 

function OLegendPlayAbleController:getCanActionConditions()
    return self:getPlayingMethodCtl():getCanActionConditions()
end 
--同步玩法信息
function OLegendPlayAbleController:synchronizeInformation(tbl,pointId)
     
    local ctr = self:getPlayingMethodCtl()
    ctr:synchronizeInformation(tbl,pointId)
  
end 
 
--退出玩法
function OLegendPlayAbleController:exitPlayingMethod(parmas)
    self:getPlayingMethodCtl():exitMethod(parmas)
end 

return OLegendPlayAbleController
