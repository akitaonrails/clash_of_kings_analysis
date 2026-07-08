--天空战场NPC
local SBFNpcAddUnders = class("SBFNpcAddUnders", cc.Layer)

local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()

local SkY_NPC_TYPE = {
    SkyGuardian = 1,--苍穹守护者  内政 
    HolyLightRanger = 2,--圣光游侠 军政管
    JusticeHunter = 3,--正义猎手  商店
}

local  NpcSpineData ={
    ["1"] = {
        fileName = "sk_holyLightRanger",
        offestX = 0,
        offestY = 128,
        name = "52661179",
    },
    
    ["2"] = {
        fileName = "sk_skyGuardian",
        offestX = 0,
        offestY = 128,
        name = "52661180", --52661180
    },

    ["3"] = {
        fileName = "sk_justiceHunter",
        offestX = 0,
        offestY = 128,
        name = "52661181",
    },

}

function getDir(type)

    if  type == "1" then 
        return 2
    elseif type == "2" then
        return 4
    elseif type == "3" then
        return 3
    elseif type == "4" then
        return 1
    end 

    return 1
end 

function SBFNpcAddUnders:ctor(cityInfo,luaMap )
    if tonumber(luaMap.sky_npc) > 0 then 
        registerNodeEventHandler(self)
        local utils = cc.FileUtils:getInstance()
        local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
        local npcData =  NpcSpineData[tostring(luaMap.sky_npc)]
        local json = dpath ..npcData.fileName..".json"
        local atlas = dpath ..npcData.fileName..".atlas"

        if utils:isFileExist(json) and utils:isFileExist(atlas) then
            self.animationObj = IFSkeletonAnimation:call("create", json, atlas)   
            self.animationObj:setAnimation(0, "dj_"..getDir(luaMap.sky_type), true)
            self.animationObj:setPosition(cc.p(npcData.offestX,npcData.offestY))
            --self.animationObj:setScale(-1)
            self:addChild(self.animationObj)
        end

        if SkY_NPC_TYPE.HolyLightRanger == tonumber(luaMap.sky_npc) then
            self.mBubble = SkyBattlefieldController:getTaskBubble(ccp(0,400),nil)
            if self.mBubble then 
                self:addChild(self.mBubble)
            end 
            local picFrame = CCLoadSprite:call("getSF", "Mail_shuliang_bg.png")
            self.m_taskRed = nil
            if picFrame then
                self.m_taskRed = cc.Sprite:createWithSpriteFrame(picFrame)
            end
            self.m_taskRed:setPosition(cc.p(25,30))
            self.m_taskRed:setScale(0.5)
            self.mBubble:addChild(self.m_taskRed)
            self:refreshTaskRed()
        end
    end 
end

function addSBFNpcAddUnders( index )
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.SKY_NPC then
        return nil
    end
    local luaMap = cityInfo:call("getLuaMap")
    -- dump(luaMap, "addSBFNpcAddUnders")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = SBFNpcAddUnders.new(cityInfo,luaMap )
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y -100))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)

    -- 添加文本
    local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    if labelBatch then
        local nameBgPic = "name_bg.png"
        local nameBg = CCLoadSprite:call("createSprite", nameBgPic)
        nameBg:setPosition(cc.p(0, -50 + 128))
        nameBg:setScaleX(1.2)
        under:addChild(nameBg)

        local index = atoi(luaMap.index)
        local npcData =  NpcSpineData[tostring(luaMap.sky_npc)]
        local name = getLang(npcData.name)
        -- local nameStr = getLang("650179", luaMap.htname)
        local nameLabel = cc.Label:createWithSystemFont(name, "Helvetica", 18, cc.size(0.0,0))
        nameLabel:setColor(cc.c3b(242, 237, 222))
        nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
        labelBatch:addChild(nameLabel, index)
        nameLabel:setPosition(pos.x, pos.y - 50 + 28)
        ret:addObject(nameLabel)
    end
   
    return ret
end

function SBFNpcAddUnders:refreshTaskRed()
    local red = SBFCampCtrl.getInstance():checkCampTaskRed()
    if self.m_taskRed then
        self.m_taskRed:setVisible(red == "1")
    end
end

function SBFNpcAddUnders:onEnter()
    registerScriptObserver(self, self.refreshTaskRed, "sky_refresh_red")
end

function SBFNpcAddUnders:onExit()
    unregisterScriptObserver(self, "sky_refresh_red")
end

return SBFNpcAddUnders