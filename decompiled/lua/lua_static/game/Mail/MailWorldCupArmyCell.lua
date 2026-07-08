--[[ 
    世界杯部队单元格
    @author: Awen
    @date: 2022-04-08
 ]]
local MailWorldCupArmyCell = class("MailWorldCupArmyCell", function() return cc.Layer:create() end)

function MailWorldCupArmyCell:create()
    local view = MailWorldCupArmyCell.new()
    Drequire("game.Mail.MailWorldCupArmyCell_ui"):create(view)
    return view
end

function MailWorldCupArmyCell:refreshCell(info, idx)
    self.ui.m_nodeIcon:removeAllChildren()
    self.ui.m_nodeLv:removeAllChildren()

    local iconStr = nil
    local nameStr = nil
    local lvStr = nil
    local countStr = nil
    if info.type == 1 then  --英雄
        self.ui.m_nodeArmy:setVisible(false)
        iconStr = CCCommonUtilsForLua:call("getPropByIdGroup","general_base",info.generalId,"pic")
        if string.isNilOrEmpty(info.marchSkinId) == false then
            iconStr = string.format("%s_%s", iconStr, info.marchSkinId)
        end
        nameStr = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","general_base",info.generalId,"name"))
        local titleStr = CCCommonUtilsForLua:call("getPropByIdGroup","general_base",info.generalId,"title")
        self.ui.m_labelName2:setString(getLang(titleStr))
        self.ui.m_labelLevel:setString(getLang("194002", info.level)) --194002=LV.{0}
    elseif info.type == 2 then  --龙
        self.ui.m_nodeArmy:setVisible(false)
        self.ui.m_labelName2:setString("")
        local baseId = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new",info.itemId,"base_id")
        nameStr = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base",baseId,"name"))
        if string.isNilOrEmpty(info.skinId) then
            iconStr = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base",baseId,"head_icon")
        else
            local key = string.format("dragon_avatar_%s", info.skinId)
            local name = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", key, "k4")
            if not string.isNilOrEmpty(name) then
                nameStr = getLang(name)
            end
            
            iconStr = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", key, "k7")
        end
        self.ui.m_labelLevel:setString(getLang("194002", info.level)) --194002=LV.{0}
    else  --部队
        self.ui.m_nodeArmy:setVisible(true)
        self.ui.m_labelName2:setString("")
        self.ui.m_labelLevel:setString("")
        local race = atoi(info.race)
        nameStr = ArmyController:call("getArmyNameById", info.armyId, race)
        iconStr = ArmyController:call("getArmyIconById", info.armyId, race)
        local armLevel = CCCommonUtilsForLua:call("getPropByIdGroup","arms",info.armyId,"level")
        lvStr = string.format("Roman_%s.png", armLevel)
        countStr = CC_CMDITOA(atoi(info.count))

        self.ui.m_labelSurvival:setString(CC_CMDITOA(atoi(info.survival)))
        self.ui.m_labelDead:setString(CC_CMDITOA(atoi(info.dead)))
    end
    -- 头像
    if info.type then
        local iconSpr = CCLoadSprite:createSprite(iconStr .. ".png")
        CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, 80)
        self.ui.m_nodeIcon:addChild(iconSpr)
    else
        local iconNode = nil
        if GlobalDataCtr.getPlayerName() == info.playerName then
            local star = ArmyController:call('getStarlvById', info.id)
            iconNode = SoldierIconCell:call("create", iconStr, 90, info.id, true, star)
        else
            iconNode = SoldierIconCell:call("create", iconStr, 90, info.id, false, info.star)
        end
        self.ui.m_nodeIcon:addChild(iconNode)
    end
    -- 名称
    self.ui.m_labelName:setString(nameStr)
    -- 等级
    if string.isNilOrEmpty(lvStr) == false then
        local spr = CCLoadSprite:createSprite(lvStr)
        self.ui.m_nodeLv:addChild(spr)
    end
end


return MailWorldCupArmyCell