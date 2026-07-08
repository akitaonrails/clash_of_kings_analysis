local DragonSoulTreasureCtr = class("DragonSoulTreasureCtr")

-----------------------消息协议-----------------------------
--请求主界面协议
local  DragonSoulTreasureCmd = class("DragonSoulTreasureCmd", LuaCommandBase)
function DragonSoulTreasureCmd.create()
    local ret = DragonSoulTreasureCmd.new()
    ret:initWithName("dragonTr.data")   
    ret:send()
end

function DragonSoulTreasureCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("FestivalActivitiesBattlePassCmd:handle error+++")
        return tbl
    end
    dump(tbl,"dragonTr.data--------")
    DragonSoulTreasureCtr.getInstance():parseData(tbl)
    return true
end
---领奖协议
local DragonSoulTreasureResetCmd = class("DragonSoulTreasureResetCmd", LuaCommandBase)
function DragonSoulTreasureResetCmd.create()
    local ret = DragonSoulTreasureResetCmd.new()
    ret:initWithName("dragonTr.reset")   
    ret:send()
end

function DragonSoulTreasureResetCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("FestivalActivitiesBattlePassGetRewardCmd:handle error+++")
        return tbl
    end  
    DragonSoulTreasureCtr.getInstance():parseResetData(tbl)
    return true
end

local DragonSoulTreasureDigCmd = class("DragonSoulTreasureDigCmd", LuaCommandBase)
function DragonSoulTreasureDigCmd.create(index)
    local ret = DragonSoulTreasureDigCmd.new()
    ret:initWithName("dragonTr.dig")
    ret:putParam("index", CCInteger:create(index))
    ret.index = index or nil
    ret:send()
end

function DragonSoulTreasureDigCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("DragonSoulTreasureDigCmd:handle error+++")
        return tbl
    end
    --dump(tbl, "FestivalActivitiesBattlePassGetTaskRewardCmd:handleReceive+++ ")
    DragonSoulTreasureCtr.getInstance():parseDigData(tbl)
    if nil ~= self.index then
        CCSafeNotificationCenter:postNotification("DragonSoulTreasureViewCell_showCard",CCInteger:create(self.index))
    end
    return true
end
-----------------------消息协议-end----------------------------

local  DragonSoulTreasureInstance =  DragonSoulTreasureInstance or nil
function DragonSoulTreasureCtr.getInstance()
	if  DragonSoulTreasureInstance == nil then
		 DragonSoulTreasureInstance = DragonSoulTreasureCtr.new()
	end
	return DragonSoulTreasureInstance
end
function DragonSoulTreasureCtr.purge()
    DragonSoulTreasureInstance = nil
end

function DragonSoulTreasureCtr:ctor()
    self.skillList = {}
    self.allData = {}
    self.digCost = 0
    self.resetCost = 0
    self.gotList = {}
    self.soulNum = 0
    self.IETM_NUM  = 25
end

---请求主界面 协议
function DragonSoulTreasureCtr:reqData()  
    DragonSoulTreasureCmd.create() 
end

function DragonSoulTreasureCtr:parseData( tbl)
    -- dump(tbl,"DragonSoulTreasureCtr:parseData-----",10)
    self:refreshData(tbl)
    CCSafeNotificationCenter:postNotification("DragonSoulTreasureView_refresh")  
    CCSafeNotificationCenter:postNotification("DragonSoulTreasureViewCell_refresh")
end

---请求主重置 协议
function DragonSoulTreasureCtr:reqResetData() 
   --金币不足 
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    if playerInfo:getProperty("gold") < self.resetCost then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100001")) 
    end
    DragonSoulTreasureResetCmd.create()
end

function DragonSoulTreasureCtr:parseResetData( tbl)
    -- dump(tbl,"DragonSoulTreasureCtr:parseData-----",10)
    self:refreshData(tbl)
    CCSafeNotificationCenter:postNotification("DragonSoulTreasureView_refresh") 
    CCSafeNotificationCenter:postNotification("DragonSoulTreasureViewCell_refresh")
end
---请求主挖掘 协议
function DragonSoulTreasureCtr:reqDigData(index)      --判断道具  是否足够
    DragonSoulTreasureDigCmd.create(index)
end

function DragonSoulTreasureCtr:parseDigData( tbl)
    -- dump(tbl,"DragonSoulTreasureCtr:parseData-----",10)
    self:refreshData(tbl)
    CCSafeNotificationCenter:postNotification("DragonSoulTreasureView_refresh")  
end

function DragonSoulTreasureCtr:refreshData(tbl)
     self.skillList = {}  
     self.digCost = tonumber(tbl.digCost)
     self.resetCost = tonumber(tbl.resetCost)
     if tbl.gotList then
        self.gotList = {}
        local gotListStr = string.split(tbl.gotList,"|")
        for i=1,#gotListStr do
           local itemStr = string.split(gotListStr[i],";")
           if #itemStr > 1 then
               local index = tostring(tonumber(itemStr[1])+1)
                self.gotList[index] = itemStr[2]
           end
        end
     end

   for i=1,#tbl.skillList do
       local item = {}
       item.skillId = tbl.skillList[i]
       table.insert( self.skillList,item)
   end
   self:updateSoulNum()
end

function DragonSoulTreasureCtr:updateSoulNum()
   local info = ToolController:call("getToolInfoByIdForLua", 215607) --//获取新手迁城道具
   self.soulNum = info:call("getCNT") or 0
end

--获得全部技能列表
function DragonSoulTreasureCtr:getAllskillList()
    if table.getn(self.allData) == 0 then
        local data = string.split(CCCommonUtilsForLua:getPropByIdGroup("data_config", "dragon_treasure", "k1"),",") 
        local cellCount = 0
        for k,v in pairs(data) do
            if cellCount % 4 == 0 then
                cellData = {}  
                table.insert(self.allData, cellData)                    
            end
            table.insert(cellData,v)
            cellCount = cellCount + 1 
        end
    end
    
    return self.allData
end
function DragonSoulTreasureCtr:getColorByQuality( quality )
    if quality < 0 or quality>6 then
        return cc.c3b(0xc7,0xbe,0xb3)
    end
    local color = { cc.c3b(0xc7,0xbe,0xb3), cc.c3b(0x56,0xe5,0x78), cc.c3b(0x45,0x99,0xf8), cc.c3b(0xaf,0x49,0xea), cc.c3b(0xe8,0x77,0x1f), cc.c3b(0xed,0xd5,0x38)}
   
    return  color[quality+1]
end


function DragonSoulTreasureCtr:createDragonSkillInfoShow(skillId,itemSize,parentNode,isTouch)
    local pic = CCCommonUtilsForLua:call("getIcon",skillId)
    local sf = CCLoadSprite:call("getSF", pic)
    if sf == nil then
        pic = "dragon_skill_1.png"
    end
    local spr = CCLoadSprite:call("createSprite", pic)
    spr:setTag(1)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, itemSize, true)
    local quality = CCCommonUtilsForLua:call("getPropById", skillId, "quality")
    local colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", atoi(quality))
    local sprBg = CCLoadSprite:call("createSprite", colorBg)
    sprBg:setTag(2)
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, itemSize, true)    
    parentNode:removeAllChildren()
    parentNode:addChild(sprBg)
    parentNode:addChild(spr)
    local advanced_level = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "advanced_level")
    advanced_level = advanced_level ~= "" and tonumber(advanced_level) or 0
    if advanced_level > 0 then
        local  advancedBg = CCLoadSprite:call("createSprite", "")
        parentNode:addChild(advancedBg)
        advancedBg:setVisible(advanced_level > 0)
        local DragonSkillUtils = Drequire('game.NewDragon.DragonSkillUtils')
        DragonSkillUtils.setAdvancedLevelBg(advancedBg,advanced_level)
    end
    
  
    --金色品质技能添加特效    
    -- if atoi(quality) >= 5 then
    --     local parNode = cc.Node:create()
    --     parNode:setTag(3)
    --     local scale = advanced_level > 0 and 1.1 or 1.2
    --     parNode:setScale(scale)
    --     parentNode:addChild(parNode)
    --     local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    --     local plistPath = rootPath .. "skinparticle/"
    --     local tblParticle = {
    --         {"4zhounian_1.plist", itemSize*0.5, itemSize*0.5-10},
    --         {"4zhounian_2.plist", itemSize*0.5, itemSize*0.5},
    --         {"4zhounian_3.plist", itemSize*0.5, itemSize*0.5},
    --         {"4zhounian_4.plist", itemSize*0.5, itemSize*0.5}
    --     }
    --     for k, v in pairs(tblParticle) do
    --         local particle = ParticleController:call("createParticleForLua", plistPath .. v[1])
    --         if particle then
    --             parNode:addChild(particle)
    --         end
    --     end
    -- end
      

    --创建触摸提示
    if  not isTouch or  isTouch == false then return end

    local touchLayer = cc.Layer:create()
        parentNode:addChild(touchLayer)
        touchLayer:setName('touchLayer')
        touchLayer:setContentSize(cc.size(itemSize, itemSize))
        touchLayer:setPosition(cc.p(0-itemSize*0.5, 0-itemSize*0.5))
        
        parentNode:setUseTouchScale(true)
        local function touchHandle( eventType, x, y )
            local curView = PopupViewController:call("getCurrentPopupView")
            local DESC_NODE_TAG = 11111
            if eventType == "began" then
                if parentNode:isVisible(true)
                    
                    and touchInside(touchLayer, x, y) then
                    parentNode:setTouchScaled(true)
                    touchLayer.x = x
                    touchLayer.y = y
                    -- local pos = iconNode:convertToNodeSpace(cc.p(x, y))
                     Dprint("createDragonSkillInfoShow-----",skillId)
                     dump(curView,"curView------")
                    if curView then
                        local newPos = curView:convertToNodeSpace(cc.p(x, y))
                    
                        
                        local name = getLang(CCCommonUtilsForLua:call("getPropById",  skillId, "name"))
                        local desc = CCCommonUtilsForLua:call("getPropById",  skillId, "desc_long")
                        local descNum = tonumber(CCCommonUtilsForLua:call("getPropById",  skillId, "desc_num"))
                        local descNumMax = tonumber(CCCommonUtilsForLua:call("getPropById",  skillId, "desc_num_max")) or 0
                        --是否显示百分比
                        local descPercent = tonumber(CCCommonUtilsForLua:call("getPropById",  skillId, "desc_num_percent")) or 0
                     
                         local percentStr = descPercent == 0 and "" or "%"
                       
                        local content1 = getLang(desc, string.format("%.2f", descNum)..percentStr)
                        local content2 = descNumMax ~= 0 and "(max"..string.format("%.2f", descNumMax)..percentStr..")" or ""
                        --- dump(content,"content------")
                            
                        local descNode = CommonItemDescNode:call("create", name, content1..content2, false)
                        curView:addChild(descNode)
                        descNode:setTag(DESC_NODE_TAG)
                        local size = descNode:getContentSize()
                        local winSize = curView:getContentSize()
                        
                        if newPos.x < size.width *0.5+10 then
                            newPos.x = size.width *0.5+10
                        elseif newPos.x > winSize.width - size.width *0.5-10 then
                            newPos.x = winSize.width - size.width *0.5-10
                        end
                        
                        descNode:call("setNameColor", self:getColorByQuality(tonumber(quality)))
                        
                        newPos.y = newPos.y + size.height * 0.5
                        if newPos.y > winSize.height - size.height *0.5-10 then
                            newPos.y = winSize.height - size.height *0.5-10
                        end
                        descNode:setPosition(newPos)
                       
                        
                        
                        return true
                    end
                end
            elseif eventType == "moved" then
                if curView:getChildByTag(DESC_NODE_TAG) and cc.pGetDistance(cc.p(touchLayer.x, touchLayer.y), cc.p(x,y)) > 20 then
                   curView:getChildByTag(DESC_NODE_TAG):removeFromParent()
                   
                end
            else
                parentNode:setTouchScaled(false)
                if curView:getChildByTag(DESC_NODE_TAG) then
                    
                   curView:getChildByTag(DESC_NODE_TAG):removeFromParent()                    
                end
            end
        end
        touchLayer:registerScriptTouchHandler(touchHandle)
        touchLayer:setTouchEnabled(true)
        touchLayer:setSwallowsTouches(false)


end



return DragonSoulTreasureCtr
