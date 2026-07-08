--龙皮肤相关
--目前只有哥斯拉龙有皮肤，皮肤配置方式为：龙数据中skinId字段=皮肤statusId，皮肤配置在表data_config中，索引key：dragon_avatar_(statusID) eg.dragon_avatar_12001016

local DragonSkinManager = class("DragonSkinManager")
local dragonSpineWidth = 600
local xmlName = "data_config"
--k4:name k5:desc k6:spine_name k7:head_icon k8:npc对话

--内城龙位置调整
local cityPosTbl = {
    ["12001016"]={
        [1] = ccp(-20,-60), --龙裔
        [2] = ccp(-23,-27), --维京
        [3] = ccp(-50,-30),--大和
        [4] = ccp(5,-30),--华夏
        [5] = ccp(5, -10), -- 阿拉伯
    },
}

local dragonSkinPos = {}

--获取皮肤龙名称
function DragonSkinManager:getSkinName(statusId)
    local key = "dragon_avatar_"..statusId
    local name = CCCommonUtilsForLua:call("getPropByIdGroup", xmlName, key, "k4")
    return name
end

--头像
function DragonSkinManager:getSkinHeadIcon(statusId)
    local key = "dragon_avatar_"..statusId
    local head_icon = CCCommonUtilsForLua:call("getPropByIdGroup", xmlName, key, "k7")
    return head_icon
end

--获取皮肤龙描述
function DragonSkinManager:getSkinDesc(statusId)
    local key = "dragon_avatar_"..statusId
    local desc = CCCommonUtilsForLua:call("getPropByIdGroup", xmlName, key, "k5")
    return desc
end

--获取皮肤龙Spine动画
function DragonSkinManager:getSkinSpineModel(statusId,width,actionName,pro)
    if pro == nil then
        pro = false
    end
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local key = "dragon_avatar_"..statusId
    local spineName = CCCommonUtilsForLua:call("getPropByIdGroup", xmlName, key, "k6")

    if spineName == "" then
        spineName = "dragon_mufu"
    end
    actionName = "animation" --动作默认为animation
    if nil == width then
        width = 600
    end
    local skin_file = rootPath..spineName..".atlas"
    local skin_json = rootPath..spineName..".json"
    if cc.FileUtils:getInstance():isFileExist(skin_json) and cc.FileUtils:getInstance():isFileExist(skin_file) then       
        local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
        if animationObj then
            animationObj:setAnimation(0, actionName, true)
            animationObj:setScale(width/dragonSpineWidth)
            animationObj:setContentSize(cc.size(99999, 99999))
            animationObj.resource_type = 1
            local raceType = CCCommonUtilsForLua:call("RACETYPE")
            if pro and cityPosTbl[statusId] then
                local pos = cityPosTbl[statusId][raceType+1]
                animationObj:setPosition(pos)
            end
        end
        return animationObj
    end
end

--获取NPC对话图
function DragonSkinManager:getSkinNPCSpr(statusId)
    local key = "dragon_avatar_"..statusId
    local spr = CCCommonUtilsForLua:call("getPropByIdGroup", xmlName, key, "k8")
    return spr
end

--给C提供
function DragonSkinManager:setSkinBaseInfo(dict)
    if nil == dict then
        return
    end
    local function setSkinData(dic,key,value)
        if dic and value ~= "" then
            dic:setObject(CCString:create(value),tostring(key))
        end
    end
    local data = dictToLuaTable(dict)
    local skinId = data.skinId or ""
    if skinId ~= "" then
        local name = self:getSkinName(skinId)
        setSkinData(dict,"name",name)
       
        local desc = self:getSkinDesc(skinId)
        setSkinData(dict,"desc",desc)

        local headIcon = self:getSkinHeadIcon(skinId) 
        setSkinData(dict,"head_icon",headIcon)
        
        local npcSpr = self:getSkinNPCSpr(skinId)
        setSkinData(dict,"npc_talk",npcSpr)
    end
end

return DragonSkinManager