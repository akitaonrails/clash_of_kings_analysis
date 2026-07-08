local upH =145
local downH =75
local cellPerLine =130
local numPerLine =4
local KINGDOM_KING_ID ="216000"
local KINGDOM_QUEEN_ID ="216001"
local tab ={
    startX,
    startY,
    count
}
local KingsGiftCell = class("KingsGiftCell", function()
    return cc.Layer:create()
end)

function  KingsGiftCell:create()
	local cell =  KingsGiftCell.new()
    if cell:init() ==false then
        return nil
    end
	return cell	
end

function KingsGiftCell:init()
    CCBLoadFile('ccbi/KingsGiftCellLua.ccbi',self)--CCBLoadFile("KingsGiftCell", this, this);
    CCCommonUtilsForLua:setButtonTitle(self.m_giftBtn,getLang("110116"))--_lang("110116").c_str()
    if GlobalData:call("getPlayerInfo"):getProperty("officer") ~= KINGDOM_KING_ID 
    and (GlobalData:call("getPlayerInfo"):getProperty("officer") ~= KINGDOM_QUEEN_ID 
        or not CCCommonUtilsForLua:isFunOpenByKey("king_right_share")) then 
        self.m_giftBtn:setVisible(false)
    end
    self.m_giftBtn:setSwallowsTouches(false)

    --registerNodeEventHandler(self)
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:registerScriptTouchHandler(onTouch)
    self:setTouchEnabled(true)

    return true
end

function KingsGiftCell:setData(info,serverId)
    self.m_info =info
    self.m_serverId =serverId
    self:refreshView()
end

function KingsGiftCell:refreshView()
    

    CCLoadSprite:call("doResourceByCommonIndex", 11, true)
    CCLoadSprite:call("doResourceByCommonIndex", 105, true)
    self.m_giftBtn:setEnabled(atoi(self.m_info.totalCount) > atoi(self.m_info.usedCount))

    local itemName = getLang(self.m_info.pDialogId)
    self.m_nameText:setString(itemName)
    local numStr =getLang("110127") .. CC_ITOA(atoi(self.m_info.totalCount) - atoi(self.m_info.usedCount)) .. "/" .. CC_ITOA(atoi(self.m_info.totalCount))
    self.m_numText:setString(numStr)
    self.m_iconContainer:removeAllChildren()


    local addItem =function(num,type,value,parent,startX,startY,count)
        if count % numPerLine ==0 then 
            startY =startY -cellPerLine
            startX =70
        end
        count =count +1
        local iconPath =RewardController:call("getPicByType", type, atoi(value))
        local itemName =CC_ITOA(num)
        local bgSprite =CCLoadSprite:createSprite("Items_icon_kuang.png")
        parent:addChild(bgSprite)
        bgSprite:setScale(0.66)
        bgSprite:setPosition(ccp(startX,startY))

        local sprite =CCLoadSprite:createSprite(iconPath)--iconPath.c_str()
        parent:addChild(sprite)
        CCCommonUtilsForLua:setSpriteMaxSize(sprite,100)
        sprite:setPosition(bgSprite:getPosition())

        local nameBG =CCLoadSprite:createSprite("frame_03.png")
        parent:addChild(nameBG)
        nameBG:setScaleX(-0.57)
        nameBG:setScaleY(-0.7)
        nameBG:setPosition(ccp(bgSprite:getPositionX(),bgSprite:getPositionY()-bgSprite:getContentSize().height*
                            bgSprite:getScale() / 2 + 15))
        local label =cc.LabelTTF:create(tostring(itemName),"Helvetica", 18)--itemName.c_str()
        label:setAnchorPoint(ccp(1,0.5))
        label:setColor(ccc3(249,218,180))
        parent:addChild(label)
        label:setPosition(ccp(bgSprite:getPositionX()+bgSprite:getContentSize().width / 2 * bgSprite:getScale()-6,nameBG:getPositionY()))
        startX = startX + 120
        tab.startY =startY
        tab.startX =startX
        tab.count =count
    end

    tab.startY =70
    tab.startX =70
    tab.count =0
    local obj ={} --CCCObject *obj=NUll

    if self.m_info.m_reward then
        for k,v in ipairs(self.m_info.m_reward) do
            obj = v
            local type = atoi(v.type)
            local num =0
            local value =0
            if type ==RewardTypeConfig.R_GOODS then 
                local item = v.value
                num =item.num
                value =item.id
            else
                num =v.value
            end
            addItem(num,type,value,self.m_iconContainer,tab.startX,tab.startY,tab.count)
        end
    end

    local totalH =math.ceil(tab.count / numPerLine) * cellPerLine + downH +upH
    local startY = downH
    local newSize =cc.size(self.m_sprItemBG:getContentSize().width,totalH-upH-downH)
    self.m_sprItemBG:setPreferredSize(newSize)
    self.m_iconContainer:setPositionY(totalH -upH)
    self.m_sprItemBG:setPositionY(totalH -upH+10)
    self.m_titleNode:setPositionY(totalH -upH)

end

function KingsGiftCell:onEnter()
    cc.Node:onEnter()
    self:setTouchEnabled(true)
end

function KingsGiftCell:onExit()
    self:setTouchEnabled(false)
    cc.Node:onExit()
end

function KingsGiftCell:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
    if isTouchInside(self.m_giftBtn,x,y) then
        return true
    end
    return false
end

function KingsGiftCell:onTouchMoved(x, y)

end

function KingsGiftCell:onTouchEnded(x, y)
    if GlobalData:call("shared"):getProperty("serverType") >= ServerType.SERVER_BATTLE_FIELD then
        YesNoDialog:call("show", getLang("138064"))--show(_lang("138064").c_str(), NULL)
        return
    end
    if (CCCommonUtilsForLua:call("isKuaFuWangZhan")) then
        YesNoDialog:call("show", getLang("170048"))
    end
    
    if atoi(self.m_info.totalCount) <= atoi(self.m_info.usedCount) or (GlobalData:call("getPlayerInfo"):getProperty("officer") ~= KINGDOM_KING_ID and 
    (GlobalData:call("getPlayerInfo"):getProperty("officer") ~= KINGDOM_QUEEN_ID) or not CCCommonUtilsForLua:isFunOpenByKey("king_right_share")) then
        return
    end
    
    if isTouchInside(self.m_giftBtn,x,y) then 
        local dis = ccpDistance(self.touchPoint, cc.p(x, y))--ccpDistance(pTouch->getLocation(), pTouch->getStartLocation())
        if dis < 20 then
            local info = nil
            if GlobalData:call("getPlayerInfo"):call("isInAlliance") then
                info = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("allianceInfo")
            end
            
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("AllianceInviteView"), "name")
            dict:setObject(CCString:create(tonumber(0)), "officeId")
            dict:setObject(CCString:create(tonumber(2)), "panelType")
            dict:setObject(CCString:create(tostring(self.m_info.presentId)), "giftId")
            dict:setObject(CCString:create(tostring(self.m_info.pDialogId)), "giftDialogId")
            dict:setObject(CCString:create(tostring("0")), "officerType")
            dict:setObject(CCString:create(tonumber(self.m_serverId)), "serverId")
            LuaController:call("openPopViewInLua", dict)
        end
     end
end


return KingsGiftCell