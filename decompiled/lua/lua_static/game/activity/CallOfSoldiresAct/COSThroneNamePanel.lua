local COSThroneNamePanel = class("COSThroneNamePanel",function()
    return cc.Layer:create()
end)

function COSThroneNamePanel:create(dict)
    local node = COSThroneNamePanel.new()
    Drequire("game.activity.CallOfSoldiresAct.COSThroneNamePanel_ui"):create(node)
    node:initView(dict)  
end

function COSThroneNamePanel:initView(dict)
    CCLoadSprite:call("loadDynamicResourceByName", "COSAct_face")
    local batchNode = nil
    if dict:objectForKey("parentNode") then
        batchNode = dict:objectForKey("parentNode")
    end
    if batchNode then
        batchNode:addChild(self)
        self:setPosition(ccp(-20,-260))
        self:setTag(15)
    end
    --检查资源是否下载完毕
    if DynamicResourceController2:call("checkDynamicResource", "COSAct_face") == false then
        self.ui.m_prepNode:setVisible(true)
    else
        local sf = CCLoadSprite:call("getSF", "dragon_head_icon.png")
        if sf then
            self.ui.m_prepNode:setVisible(false)
            self.ui.m_serverBG:setSpriteFrame(sf)
        end
    end
    
    local selfServerId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("selfServerId")
    local currentSerId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("currentServerId")
    -- self.ui.m_countryNum:setString(currentSerId)--当前服务器
    self.score = COSDataController.getInstance().serverScoreNum
    self.ui.m_scoreLabel:setString(self.score.."/???,???,???")
    self.ui.m_proSpr:setScaleX(0.01)
    self:addParticle()
end

function COSThroneNamePanel:onEnter()
    registerScriptObserver(self,self.refreshView,"msg.COSDataChange.refreshView")
    registerScriptObserver(self,self.refreshView,"msg.COSDataChange.getScore")
    if self.entery ~= nil then
        self.entery = nil
    end      
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))      
end

function COSThroneNamePanel:onExit() 
    unregisterScriptObserver(self,"msg.COSDataChange.refreshView")
    unregisterScriptObserver(self,"msg.COSDataChange.getScore")
    if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
    end 
end

function COSThroneNamePanel:refreshView(dict)
    if dict == nil then
        return
    end
    local data = dictToLuaTable(dict)
    -- dump(data,"hxq COSThroneNamePanel data is ")
    --n:死亡士兵数量
    --s|long|服务器总积分，与原先的n同级，n也变成了long型
    local num = tonumber(data.n) or 0
    self.score = CC_CMDITOAL(tonumber(data.s) or self.score)
    self.ui.m_scoreLabel:setString(self.score.."/???,???,???")
    if num > 0 then  
        self:showFlyHint(num)    
    end
end

function COSThroneNamePanel:showFlyHint(num)
    self.ui.m_flyLabel:stopAllActions()
    self.ui.m_flyLabel:setPosition(ccp(60,660))
    self.ui.m_flyLabel:setOpacity(0)
    self.ui.m_flyLabel:setScale(1)

    self.ui.m_flyLabel:setString(getLang("182213",num))
    local move_to = cc.MoveTo:create(0.9,ccp(60,700))
    local fade_in = cc.FadeIn:create(0.2)
    local fade_out = cc.FadeOut:create(1)
    local scale_to = cc.ScaleTo:create(0.1,1.3,1.3)
    local scale_back = cc.ScaleTo:create(0.6,1,1)
    local spwan = cc.Spawn:create(fade_in,move_to,scale_to)
    local seq = cc.Sequence:create(spwan,scale_back,fade_out)
    self.ui.m_flyLabel:runAction(seq)
end

function COSThroneNamePanel:updateTime(dt)    
    local nowtime = getTimeStamp()
    local endTime = COSDataController.getInstance().endTime/1000
    local startTime = COSDataController.getInstance().startTime/1000
    if nowtime < endTime then
        local stillTime = endTime - startTime
        local lessTime = endTime - nowtime            
        if lessTime < 0 then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self:setVisible(false)
        else
            self.ui.m_timeLabel:setString(CC_SECTOA(lessTime))
            local percent = lessTime / stillTime
            self.ui.m_proSpr:setScaleX(percent)  
        end              
    else
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self:setVisible(false)
    end    
end

function COSThroneNamePanel:addParticle()
    self.ui.m_parNode:removeAllChildren()
    self.ui.m_parNode:setVisible(false)
    local sf = CCLoadSprite:call("getSF", "icon_sword.png")
    if sf then
        local spr1 = CCLoadSprite:createSprite("icon_sword.png")
        local spr2 = CCLoadSprite:createSprite("icon_sword.png")
        spr2:setFlipX(true)
        spr1:setAnchorPoint(ccp(0,0))
        spr2:setAnchorPoint(ccp(0,0))
        spr2:setPosition(-39,0)
        local sprNode1 = cc.Node:create()
        local sprNode2 = cc.Node:create()
        sprNode1:addChild(spr1)
        sprNode2:addChild(spr2)
        
        sprNode1:setPosition(-17,-16)
        sprNode2:setPosition(17,-16)
        self.ui.m_parNode:addChild(sprNode1)
        self.ui.m_parNode:addChild(sprNode2)
        local rot_to1 = cc.RotateTo:create(0.3,-60)
        local rot_back1 = cc.RotateTo:create(0.1,0)
        local rot_to2 = cc.RotateTo:create(0.3,60)
        local rot_back2 = cc.RotateTo:create(0.1,0)
        local delay = cc.DelayTime:create(3.0)
        local rep1 = cc.RepeatForever:create(cc.Sequence:create(rot_to1,rot_back1,rot_to1,rot_back1,rot_to1,rot_back1,delay))
        local rep2 = cc.RepeatForever:create(cc.Sequence:create(rot_to2,rot_back2,rot_to2,rot_back2,rot_to2,rot_back2,delay))
        sprNode1:runAction(rep1)
        sprNode2:runAction(rep2)
    end

    local parTbl = {
        {"gongjibattle_1.plist",0,10},
        {"gongjibattle_2.plist",0,10},
    }
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    for k, v in pairs(parTbl) do       
		local plistPath = rootPath .. "skinparticle/" .. v[1]
		local particle = ParticleController:call("createParticleForLua", plistPath)
		if particle then
			particle:setPosition(v[2], v[3])
			self.ui.m_parNode:addChild(particle)
		end
    end            
end

return COSThroneNamePanel
