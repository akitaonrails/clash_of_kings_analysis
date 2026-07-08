-- @Author: yanwei
-- @Date: 2021-12-29 10:34:19
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-12-29 10:34:19
-- 装备套装详情
local EquipmentSuitDetail = class('EquipmentSuitDetail', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
local SuitCell = class('SuitCell', cc.Node) --装备图片
local SuitAttributeCell = class('SuitAttributeCell', cc.Node) -- 套装属性
SuitAttributeCell.CellHeight = 30

function EquipmentSuitDetail:create(suitId, heroId)
    local view = EquipmentSuitDetail.new()
    CCLoadSprite:call("loadDynamicResourceByType", CCLoadSpriteType.CCLoadSpriteType_GOODS);
    CCLoadSprite:call("loadDynamicResourceByType", CCLoadSpriteType.CCLoadSpriteType_EQUIP);
    CCLoadSprite:call("doResourceByCommonIndex", 11, true);
    CCLoadSprite:call("doResourceByCommonIndex", 305, true);
    Drequire("game.equipment.retrofit.EquipmentSuitDetail_ui"):create(view, 0)
    if view:initView(suitId, heroId) then
        return view
    end
end

function EquipmentSuitDetail:initView(suitId, heroId)
    -- init
    local sinfo = EquipmentController:call("getSuitInfoById", suitId)
    if not sinfo then
        return false
    end
    self.m_suitInfo = sinfo
    self.m_suitId = suitId --新装备读取强化信息用
    self.m_heroId = heroId
    -- bg
    local size = self.ui.m_bgNode:getContentSize()
    local height = 0
    local iconName = 'technology_09.png'
    while height<size.height do
        local spr = CCLoadSprite:createSprite(iconName)
        spr:setAnchorPoint(cc.p(0,0))
        spr:setPositionY(height)
        self.ui.m_bgNode:addChild(spr)
        height = height+100
    end
    size = self.ui.m_mainNode:getContentSize()
    height = -111-27
    iconName = 'Bottom frame03.png'
    while height>-size.height+100 do
        local spr = CCLoadSprite:createSprite(iconName)
        spr:setAnchorPoint(cc.p(0.5,1))
        spr:setPositionY(height)
        self.ui.m_nodeCntBg:addChild(spr)
        height = height-54
    end
    
    self:initTop()
    self:initContent()

    return true
end

function EquipmentSuitDetail:initTop()
    -- 头部
    local sprname = CCCommonUtilsForLua:call("getIcon",tostring(self.m_suitId))
    local spr = CCLoadSprite:createSprite(sprname, CCLoadSpriteType.CCLoadSpriteType_EQUIP)
    spr:setAnchorPoint(ccp(0.5, 0.5))
    CCCommonUtilsForLua:setSpriteMaxSize(spr, 100, true)
    self.ui.m_iconNode:addChild(spr)
    self.ui.m_desLabel:setString(getLang(self.m_suitInfo:call('getDes')))
end

function EquipmentSuitDetail:initContent()
    -- 中间
    local scrollview = Utils.createScrollView(self.ui.m_listNode)
    self.ui.m_nodeContent:retain()
    self.ui.m_nodeContent:removeFromParent()
    scrollview:addChild(self.ui.m_nodeContent)
    self.ui.m_nodeContent:release()
    local height = 800

    self.ui.m_desTips:setVisible( CCCommonUtilsForLua:isFunOpenByKey("equipment_retrofit_advance") )
    self.ui.m_desTips:setString(getLang('52045627'))
    
    -- 装备
    local allEquip = self.m_suitInfo:getProperty('m_equip')
    local num = math.min(#allEquip, 6)
    for i = 1, num do
        local cell = SuitCell:create(allEquip[i], self.m_heroId)
        local j = i-1
        cell:setPositionX((j % 2) *  299)
        cell:setPositionY(-math.floor(j / 2) * 103)
        self.ui.m_mountNode:addChild(cell)
        if (i % 2 == 0) then
            -- 加上横线
            local line = CCLoadSprite:createSprite("commond520_TIPS_line2.png")
            line:setAnchorPoint(cc.p(0.5, 0.5))
            line:setPositionY(-math.floor(j / 2) * 103)
            self.ui.m_lineNode:addChild(line)
        end
    end

    -- 装备加成
    local suitHeight = 0
    self.m_suits = EquipmentController:getSuitsByHeroId(self.m_heroId, self.m_suitId)
    local function createTitle(title)
        -- 标题
        local lbl = cc.Label:create()
        lbl:setSystemFontSize(18)
        lbl:setString(title)
        lbl:setColor(cc.c3b(237, 201, 171))
        lbl:setPositionX(320-self.ui.m_nodeSuitAttr:getPositionX())
        self.ui.m_nodeSuitAttr:addChild(lbl)
        local space = 5
        suitHeight = suitHeight - space
        lbl:setPositionY(suitHeight)
        suitHeight = suitHeight - SuitAttributeCell.CellHeight - space
    end
    for i, suitAttr in ipairs(self.m_suits) do
        local buffInfo = suitAttr.buffInfo
        local active = suitAttr.active
        local suitId = suitAttr.suitId
        local suitInfo = EquipmentController:call('getSuitInfoById', suitId)
        local suitIcon = suitInfo:call('getSuitIcon')
        local colors = EquipmentController:getSuitColorVec3(suitInfo, active)
        local dialog = {getLang('190002'),'(', buffInfo:call('getNeedEquipCnt'),'):',getLang(buffInfo:call('getShowDia'))}
        dialog = table.concat(dialog, '')

        -- title
        if i == 1 or suitId ~= self.m_suits[i-1].suitId then
            local title = getLang(suitInfo:call('getSuitName'))
            createTitle(title)
        end
        -- content
        local suitAttrCell = SuitAttributeCell:create()
        suitAttrCell:refreshCell(suitIcon, dialog, buffInfo:call('getBuffStr'))
        suitAttrCell:setCellColors(colors)
        if CCCommonUtilsForLua:isFunOpenByKey("equipment_retrofit_advance") then
            suitAttrCell:setCellColors( {cc.c3b(126, 116, 104),cc.c3b(126, 116, 104)} )
        end
        self.ui.m_nodeSuitAttr:addChild(suitAttrCell)
        suitAttrCell:setPositionY(suitHeight)
        suitHeight = suitHeight - SuitAttributeCell.CellHeight
    end
    self.ui.m_showLabel:setString(getLang('190002'))
    suitHeight = self.ui.m_nodeSuitAttr:getPositionY()+suitHeight
    height = -suitHeight-self.ui.m_rootAttr:getPositionY()

    -- 强化加成
    local suits = EquipmentController:getSuitAndSuitEquipsOnBody(self.m_heroId)--套装数组
    local ownKindsCnt = 0
    if suits[self.m_suitId] then
        ownKindsCnt = #suits[self.m_suitId]
    end
    local space = 40
    height = height+space
    self.ui.m_rootStrengthen:setPositionY(-height)
    local openResonance = EquipmentController:getSuitEquipResonanceLv(self.m_suitId, self.m_heroId)
    local bt2flag = isFunOpenByKey("suit_streng_effect");--openResonance > 0; 套装即显示
    if bt2flag then
        self.ui.m_showLabel2:setString(_lang("221221"))
        local effResonance = EquipmentController:call("getInstance"):getProperty('m_equipmentStrengthenk4')
        effResonance = effResonance[ownKindsCnt]
        --触发了强化套装共鸣
        if(effResonance and effResonance>0)then
            local txt = getLang("221223",ownKindsCnt,effResonance)
            txt = {getLang("221221") ,  txt}
            txt = table.concat(txt, '')
            self.ui.m_showLabel2:setString(txt)
        end

        local maxLabelNum = 5
        local resonInfo = self.m_suitInfo:getProperty('ResonanceInfo');
        if(#resonInfo==0)then
            self.ui.m_showLabel2:setString("")
        end
        for i,v in ipairs(resonInfo) do
            local gInfo = v
            if gInfo then
                local gLvl = gInfo:call('getStrengthLv')
                local j = i
                j = math.min(j, maxLabelNum)
                local enableFlag = openResonance >= gLvl -- 激活
                local txt_l = self.ui['m_resEffDesc'..j]
                local txt_r = self.ui['m_resEff'..j]
                
                --set color
                local colors = EquipmentController:getSuitColorVec3(self.m_suitInfo, enableFlag)
                txt_l:setColor(colors[1])
                txt_r:setColor(colors[2])

                if CCCommonUtilsForLua:isFunOpenByKey("equipment_retrofit_advance") then
                    txt_l:setColor( cc.c3b(126, 116, 104) )
                    txt_r:setColor( cc.c3b(126, 116, 104) )
                end
                --set left text
                local str2 = getLang("221222", gLvl)
                txt_l:setString(str2)

                --set right text
                --content
                local content = gInfo:call('getEffectDesc', enableFlag, effResonance)
                txt_r:setString(content)
                txt_r:setPositionX(txt_l:getContentSize().width + 80)
            end
        end
        height = height+200
    end
    self.ui.m_nodeContent:setPositionY(height)
    local viewSize = scrollview:getViewSize()
    local contentSize = cc.size(viewSize.with, height)
    scrollview:setContentSize(contentSize)
    scrollview:setContentOffset(cc.p(0, viewSize.height-contentSize.height))
end

function EquipmentSuitDetail:onEnter()
    -- body
    self:call("setTitleName", getLang('190001'))-- 套装详情
end

function EquipmentSuitDetail:onExit()
    -- body
end

---------------suitcell---------------
function SuitCell:create(equipId, heroId)
    local cell = SuitCell.new()
    CCBLoadFile('EquipmentSuitCell', cell)
    if cell:initCell(equipId, heroId) then
        return cell
    end
end

function SuitCell:initCell(equipId, heroId)
    -- 初始化
    self.m_equipId = equipId
    self.m_heroId = heroId
    local info = EquipmentController:call('getEquipInfoById', equipId)
    if (not info) then
        return false
    end

    self.m_nameLabel:setString(_lang(info:call('getName')))
    local suitColor = info:call('getColor')
    if (suitColor == SuitColor.ORANGE) then
        self.m_nameLabel:setColor(cc.c3b(232, 119, 31))
    end
    if (suitColor == SuitColor.GOLDEN) then
        self.m_nameLabel:setColor(cc.c3b(237, 213, 56));
    end
    
    local bgTT = CCCommonUtilsForLua:call('getToolBgByColor', suitColor)
    local bg = CCLoadSprite:createSprite(bgTT)
    bg:setAnchorPoint(cc.p(0.5, 0.5))
    CCCommonUtilsForLua:setSpriteMaxSize(bg, 80, true)
    self.m_bgNode:addChild(bg)
    
    local iconName = CCCommonUtilsForLua:call('getIcon', tostring(info:call('getEquipId')))
    local icon = CCLoadSprite:createSprite(iconName)
    icon:setAnchorPoint(cc.p(0.5, 0.5))
    CCCommonUtilsForLua:setSpriteMaxSize(icon, 80, true)
    self.m_iconNode:addChild(icon)
    EquipmentController:tryAddStrengthNumOnEquip(self.m_equipId,self.m_iconNode,self.m_heroId)

    local wear = false
    local myEquipInfo = nil
    local function func(_info)
        if(_info:call('getEquipId')==self.m_equipId and _info:call('getBeOn') and _info:call('getHeroId') == self.m_heroId) then
            wear = true
            myEquipInfo = _info
        end
    end
    local handler = luaRegisterHandler(func)
    EquipmentController:call("dumpMyEquipsForLua", handler)
    if not wear then
        CCCommonUtilsForLua:setSpriteGray(icon, true)
        CCCommonUtilsForLua:setSpriteGray(bg, true)
    end


    if CCCommonUtilsForLua:isFunOpenByKey("equipment_retrofit_advance") then
        CCCommonUtilsForLua:setSpriteGray(icon, true)
        CCCommonUtilsForLua:setSpriteGray(bg, true)
    end
    
    -- suit stone
    local data = {equipId = equipId, layout = 'left'}
    if myEquipInfo then
        data.eUuid = myEquipInfo:call('getUuid')
    end
    Drequire("game.equipment.EquipmentIcon"):createSuitStone(self.m_nodeSuit, data)
    return true
end

----------SuitAttributeCell-------
function SuitAttributeCell:create()
    local cell = SuitAttributeCell.new()
    cell:initCell()
    return cell
end

function SuitAttributeCell:initCell()
    -- icon
    self.m_icon = CCLoadSprite:createSprite('suit_1.png')
    self.m_icon:setScale(0.25)
    self:addChild(self.m_icon)
    -- lbl1
    self.m_lblEffect = cc.Label:create()
    self.m_lblEffect:setAnchorPoint(cc.p(0, 0.5))
    self.m_lblEffect:setSystemFontSize(18)
    self.m_lblEffect:setPositionX(17)
    self:addChild(self.m_lblEffect)
    -- lbl2
    self.m_lblValue = cc.Label:create()
    self.m_lblValue:setAnchorPoint(cc.p(0, 0.5))
    self.m_lblValue:setSystemFontSize(18)
    self:addChild(self.m_lblValue)
    -- marquee
    self.m_lblEffectM = cc.Marquee:createEasy("", {x=0, y=0, width=430, height=30}, 18, 8)
    self.m_lblEffectM:setPosition(ccp(17,-15))
    self:addChild(self.m_lblEffectM)
end

function SuitAttributeCell:refreshCell(suitIcon, desc, value)
    --刷新
    self.m_icon:setSpriteFrame(CCLoadSprite:loadResource(suitIcon..'.png'))
    self.m_lblEffect:setString(desc)
    self.m_lblEffectM:setString(desc)
    self.m_lblValue:setString(value)
    
    if self.m_lblEffect:getContentSize().width > 430 then
        self.m_lblEffect:setVisible(false)
        self.m_lblEffectM:setVisible(true)
        self.m_lblValue:setPositionX(self.m_lblEffectM:getPositionX()+430)
    else
        self.m_lblEffect:setVisible(true)
        self.m_lblEffectM:setVisible(false)
        self.m_lblValue:setPositionX(self.m_lblEffect:getPositionX()+self.m_lblEffect:getContentSize().width)
    end
end

function SuitAttributeCell:setCellColors(colors)
    self.m_lblEffect:setColor(colors[1])
    self.m_lblValue:setColor(colors[2])
    self.m_lblEffectM:setTextColor(colors[1])
end

return EquipmentSuitDetail