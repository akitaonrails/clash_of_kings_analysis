-- @Author: yanwei
-- @Date: 2022-02-24 16:05:06
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-24 16:05:06
-- 处理一些常用的基础方法
local DungeonBase = class('DungeonBase')
local DungeonCard = Drequire('game.dungeon.DungeonCard')

function DungeonBase:createRole()
    -- 创建自己的形象
    local node = DungeonCard:create()

    return node
end

function DungeonBase:createMonster(monsterId)
    -- 创建敌人
    local node = DungeonCard:create(monsterId)
    return node
end

function DungeonBase:createThemeRole()
    -- 主题活动创建自己的形象
    local ThemeGuideFightCard =  Drequire("game.ThemeGuide.ThemeGuideBattle.ThemeGuideFightCard")
    local node = ThemeGuideFightCard:create()

    return node
end

function DungeonBase:createThemeMonster(monsterId)
    -- 主题活动创建敌人
    local ThemeGuideFightCard =  Drequire("game.ThemeGuide.ThemeGuideBattle.ThemeGuideFightCard")
    local node = ThemeGuideFightCard:create(monsterId)
    return node
end


function DungeonBase:setDisplayPower(myType, otherType, lbl, spr)
    -- 设置玩家展示战斗力
    local control = DungeonController:getInstance()
    local dungeonModel = control:getDungeonModel()
    local power, factor = dungeonModel:getDisplayPower(myType, otherType)
    lbl:setString(utils.splitNum(power))
    local color = cc.c3b(255,255,255)
    factor = tonumber(factor)
    if factor>1 then
        color = cc.c3b(0,255,0) --cc.c3b(255,0,0)
    elseif factor < 1 then
        color = cc.c3b(255,0,0) --cc.c3b(0,255,0)
    end
    lbl:setColor(color)
    if spr then
        spr:setVisible(true)
        local path = 'Recharge_jiantou1.png'
        spr:setScale(1)
        local rotate = -90
        if factor<1 then
            path = 'Recharge_jiantou.png'
            rotate = 90
            spr:setScale(0.65)
        elseif factor==1 then
            spr:setVisible(false)
        end
        spr:setRotation(rotate)
        spr:setSpriteFrame(CCLoadSprite:call("loadResource", path))
    end
    return color, power, factor
end

function DungeonBase:setLblSize(lbl, maxWidth, maxScale)
    -- 限制文本的宽度
    maxScale = maxScale or 1
    local width = lbl:getContentSize().width
    local scale = maxWidth/width
    lbl:setScale(math.min(maxScale, scale))
end

function DungeonBase:setBackGround(spr, groupId)
    -- 设置背景
    local control = DungeonController:getInstance()
    local configModel = control:getConfigModel()
    local groupCfg = configModel:getDungeonGroupById(groupId)
    CCLoadSprite:call("loadDynamicResourceByName", "dungeon_bg_face")
    spr:setSpriteFrame(CCLoadSprite:call("loadResource", groupCfg.background..".png"))
end

function DungeonBase:setThemeBackGround(spr, groupId)
    -- 主题设置背景
    local control = DungeonController:getInstance()
    local configModel = control:getConfigModel()
    local groupCfg = configModel:getDungeonGroupById(groupId)
    spr:setSpriteFrame(CCLoadSprite:call("loadResource", groupCfg.background..".png"))
end

function DungeonBase:createPlayerHeader(size)
    -- 创建玩家头像
    size = size or 60
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local info_pic = playerInfo:getProperty("pic")
    local info_picVer = playerInfo:getProperty("picVer")
    local info_uid = playerInfo:getProperty("uid")
    local head = cc.Node:create()
    local picName = info_pic .. ".png"
	local pic = CCLoadSprite:call("createSprite", picName, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
	CCCommonUtilsForLua:setSpriteMaxSize(pic, size, false)
    head:addChild(pic)

    local picVer = tonumber(info_picVer)
    local uid = info_uid
    if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
        self.m_headImgNode = HFHeadImgNode:call("create")
        self.m_headImgNode:call("initHeadImgUrl2", head, CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer), 1.0, size, true)
    end
    return head
end

return DungeonBase