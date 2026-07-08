--阵法主界面

local TacticalDepMainView = class("TacticalDepMainView",function ( )
    return ArcPopupBaseView:call("create", 5)
end)
local SPE_BUILD_FLAG = 9990001
local soldire_dis_x = 35 --士兵间隔x
local soldire_dis_y = 30
local MSG_HIDE_SOLDIREBATCHNODE = "msg.hide.soldierBatchNode"
TacticalDepMainView.__index = TacticalDepMainView

--对应阵法的翻页图
--注意:输出的图片应该是镜像,scale_to 是1到-1的变化
local pageSprTbl = {
    [1]={left="Tactical_left1.png",right="Tactical_right1.png"},
    [2]={left="Tactical_left2.png",right="Tactical_right2.png"},
}

--坐标系旋转
local angleX = math.rad(30)
local angleY = math.rad(48)
local function changePosOnMap( _x,_y )
    local x = _x * math.cos(angleX) - _y * math.sin(angleY)
    local y = _y * math.cos(angleY) + _x * math.sin(angleX)
    return ccp(x,y)
end

function TacticalDepMainView:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "tactical_face")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch1")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch2")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch3")
    
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_15qiang")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_15qishe")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_15nu")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_15chongche")

    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_16toushi")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_16dun")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_16gong")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_16qi")

    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_17chongche")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_17dun")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_17gong")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_17nu")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_17qi")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_17qiang")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_17qishe")
        CCLoadSprite:call("loadDynamicResourceByName", "newMarch_17qishe1")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_17toushi")
   
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_18chongche")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_18dun")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_18gong")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_18nu")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_18qi")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_18qi1")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_18qiang")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_18qishe")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_18toushi")
    
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_skill")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_body")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_head")
    
    self.ctl = TacticalDepController.getInstance()
    -- self.ctl:initInfo()
end

function TacticalDepMainView:create( )
    local view = TacticalDepMainView.new()
    Drequire("game.TacticalDeploy.TacticalDepMainView_ui"):create(view)
    if view:initView() then
        return view
    end
end

function TacticalDepMainView:initView( )    
    local realSize = cc.Director:getInstance():getIFWinSize()
    local base_height = 852
    local node_height = 600
    if CCCommonUtilsForLua:isIosAndroidPad() then
        base_height = 2048
        node_height = 550
        self.ui.m_soldierBatchNode:setScale(0.8)  
    end
    local dis_h = realSize.height - base_height
    -- self.ui.m_soldierBatchNode:setPositionY(node_height + dis_h/2)    
    self.ui.m_racNode:setPositionY(-dis_h/2)
    self.ui.m_soldierBatchNode:removeAllChildren()
    local function TouchEvent(eventType,x,y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(TouchEvent)
    self.ui.m_touchLayer:setSwallowsTouches(false)
    self.ui.m_lockNode:setVisible(false)
    self.ui.m_pSprRed:setVisible(false)

    --上一次阵法索引
    self.currentIndex = cc.UserDefault:getInstance():getIntegerForKey("TacticalDepMainView_index",1)
    self.ui.m_titleTxt:setString(getLang("9700201"))     
    self:reqData()
    self:TurnPage(0)
    return true
end

--请求阵法信息
function TacticalDepMainView:reqData()
    self.ctl:reqData()
end

--刷新界面
function TacticalDepMainView:refreshView(Ref)
    local show_type
    if Ref then
        show_type = Ref:getCString()
    end
    --显示self.currentIndex对应阵法
    if self.currentIndex and self.currentIndex>=1 and self.currentIndex<= #self.ctl.TacticalXMLInfo then
        local info = self.ctl.TacticalXMLInfo[self.currentIndex]
        if info then
           self.AormationId = info.id
           self.AormationInfo = self.ctl.TacticalActData[self.AormationId]
        end
    end
    
    --阵法底部图标透明度调节
    for i=1,2 do
        if i == self.currentIndex then
            self.ui["m_tactical_"..i]:setOpacity(255)
        else
            self.ui["m_tactical_"..i]:setOpacity(120)
        end        
    end

    -- dump(self.AormationInfo,"hxq self.AormationInfo is ")
    if self.AormationInfo then
        self.ui.m_title2:setString(getLang(self.AormationInfo.name))
        self.ui.m_aormationName:setString(getLang(self.AormationInfo.name))
        self.ui.m_tipsLabel:setString(getLang(self.AormationInfo.desc))
        self.pictureBG = self.AormationInfo.picture..".png"
        self.AormationId = self.AormationInfo.id        
        --消息通知的刷新，士兵不再重新创建一次
        if show_type == nil then
            self:SprFadeOut()
            self:showSoldireAction(self.AormationId)
            self.redTipState = nil
            self:checkRedTipState()
        end        
        self.state = self.AormationInfo.state
        -- dump(self.state,"hxq self.state is ")
        self:setGuardParticle(false)
        if self.state == -1 then
            self.ui.m_lockNode:setVisible(true)
        else
            self.ui.m_lockNode:setVisible(false)
            if self.state == 0 then
                self.ui.m_guardLabel:setString(getLang("9700205"))--9700224 守城使用中
            elseif self.state == 1 then
                self.ui.m_guardLabel:setString(getLang("9700224"))--9700224 守城使用中
                self:setGuardParticle(true)
            elseif self.state == 2 then
                self.ui.m_guardLabel:setString(getLang("9700225"))-- 9700225出征中
            end
        end
    end   
end

function TacticalDepMainView:onEnter(  )
    self.redTipState = nil
    self:checkRedTipState()
    --进场动画1
    self.ui.m_groundBG:setOpacity(200)
    local fadein = cc.FadeIn:create(1)
    local moveto = cc.MoveTo:create(2,ccp(340,40))
    local spwan = cc.Spawn:create(fadein,moveto)
    self.ui.m_groundBG:runAction(spwan)
    local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE)
    if layer then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("hide"),"show")
        CCSafeNotificationCenter:call("postNotification", MSG_HIDE_SOLDIREBATCHNODE, dict) --隐藏校场中的士兵
        layer:call("onMoveToSpeBuildAndPlay", SPE_BUILD_FLAG) 
    end    
    registerScriptObserver(self,self.refreshView,"TacticalDepMainView.refreshView")
    registerScriptObserver(self,self.setGuardFunc,"msg_battleview_aormation")
end

function TacticalDepMainView:onExit()
    unregisterScriptObserver(self,"TacticalDepMainView.refreshView")
    unregisterScriptObserver(self,"msg_battleview_aormation")
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("show"),"show")
    CCSafeNotificationCenter:call("postNotification", MSG_HIDE_SOLDIREBATCHNODE, dict) --恢复显示校场士兵
    
    cc.UserDefault:getInstance():setIntegerForKey("TacticalDepMainView_index",self.currentIndex)
	cc.UserDefault:getInstance():flush()
end

function TacticalDepMainView:onTouchBegan(x,y)
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.touchBegin=ccp(x,y)
        self.onTouch = true
        return true
    end
end

function TacticalDepMainView:onTouchMoved(x,y)
    if not isTouchInside(self.ui.m_touchLayer,x,y) then
        self.onTouch = false
    end
end

function TacticalDepMainView:onTouchEnded(x,y)
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        --向左翻,必须点击在书页的右侧，向左滑动或单击
        if self.touchBegin.x  > 320 and (self.touchBegin.x - x > 20 or self.touchBegin.x - x < 10) then
            if self.currentIndex < #self.ctl.TacticalXMLInfo then                
                self.currentIndex = self.currentIndex  + 1
                self:TurnPage(0)
                self:refreshView()
            end             
        --向右     
        elseif  self.touchBegin.x  < 319 and (x - self.touchBegin.x > 20 or x - self.touchBegin.x < 10)  then
            if self.currentIndex > 1 then                                
                self.currentIndex = self.currentIndex  - 1
                self:TurnPage(1)
                self:refreshView()
            end            
        end
    end
end

--设置兵种站队 
function TacticalDepMainView:setSoldierQueues(soldierTbl)
    if nil == soldierTbl or #soldierTbl == 0 then
        MyPrint("error!! TacticalDepMainView:setSoldierQueues soldierTbl is nil")
        return
    end

end

--排兵布阵
function TacticalDepMainView:showSoldireAction(AormationId)
    if nil == AormationId then
        return
    end
    self.ui.m_soldierBatchNode:stopAllActions()
    self.ui.m_soldierBatchNode:removeAllChildren()    
    local soldiresTotalInfo = {} --所有士兵列表
    local soldireQueueTbl = {} --筛选出x坐标相同的放到一个列表中，一排一排加载出来

    ---------------------块状分布测试数据-----------------------------
    --起点，终点，缩放
    local blockPoints = {
        [1] = {start_pos = ccp(210,130),end_pos = ccp(210,-190),scale = 1,type = 1}, --这是一排兵
        [2] = {start_pos = ccp(160,160),end_pos = ccp(-10,50),scale = 0.6,type = 2}, --这是一块儿区域的兵
        [3] = {start_pos = ccp(-30,-60),end_pos = ccp(-210,-60),scale = 0.6,type = 4}, --这是一列兵
        [4] = {start_pos = ccp(0,0),end_pos = ccp(0,0),scale = 1,type = 3}, --这是一个兵
    }
    ---------------------块状分布测试数据-----------------------------

    --播放动画
    --参数:Sprite postion
    local function runAct(spr,originPos,startPos,endPos)
        spr:setOpacity(0)
        spr:setPosition(startPos)
        local moveTime = 0.1 --0.1——2秒
        local distance = originPos.x + 210
        moveTime = 2* distance/450        
        local delay = cc.DelayTime:create(0.3)        
        local fadeIn = cc.FadeIn:create(0.3)
        local moveTo = cc.MoveTo:create(moveTime,endPos)
        local fun = cc.CallFunc:create(
            function()              
                spr:showMoveAction()
            end
        )
        local fun2 = cc.CallFunc:create(
            function()
                self.count = self.count + 1
                if self.count == self.soldireNum then
                    spr:stopAllActions()
                    self:showAttackAni()
                end
            end
        )
        local spwan = cc.Spawn:create(fadeIn,moveTo,fun)
        local seq = cc.Sequence:create(delay,spwan,fun2)
        spr:runAction(seq)        
    end
    --创建单个士兵，参数类型，缩放，位置()
    local function createOneSoldire(type,scale,pos)
        local soldierSpr = Drequire("game.TacticalDeploy.Dynamic_Soldiers"):create(type)
        soldierSpr:setScale(scale)
        end_pos = changePosOnMap(pos.x,pos.y)
        start_pos = changePosOnMap(-300,pos.y)
        soldierSpr:setEndPos(end_pos)
        self.ui.m_soldierBatchNode:addChild(soldierSpr)
        runAct(soldierSpr,pos,start_pos,end_pos) 
    end

    --创建一排士兵，x坐标相同
    local function createQueue(tbl)
        for k,v in pairs(tbl or {}) do
            local type = v.type
            local scale = v.scale
            local pos = v.pos
            createOneSoldire(type,scale,pos)
        end
    end

    --解析配置表起点终点，加载士兵
    local function setSoldiersQueue(type,startPos,endPos,scale)
        local num_x = math.ceil(math.abs( startPos.x - endPos.x )/soldire_dis_x)
        local num_y = math.ceil(math.abs( startPos.y - endPos.y )/soldire_dis_y)
        if num_x == 0 then
            num_x = 1
        end
        if num_y == 0 then
            num_y = 1
        end
        local pos_x = startPos.x
        local pos_y = startPos.y
        for i=1,num_x do            
            for j=1,num_y do
                soldiresTotalInfo[#soldiresTotalInfo+1] = {type = type,scale = scale,pos = ccp(pos_x,pos_y)}
                pos_y = pos_y - soldire_dis_y
            end
            pos_x = pos_x - soldire_dis_x
            pos_y = startPos.y
        end
    end
    --解析表
    local function parseXML()
        for k, v in pairs(self.ctl.SoldirePositionTbl or {}) do
            if v.aormationid == tostring(AormationId) then
                local type = tonumber(v.type)
                local scale = tonumber(v.scale)
                local startPos = ccp(v.start_x,v.start_y)
                local endPos = ccp(v.end_x,v.end_y)
                setSoldiersQueue(type,startPos,endPos,scale)
            end
        end
        local tempTbl = {}
        for k,v in pairs(soldiresTotalInfo) do
            local key = tostring(v.pos.x)
            if nil == tempTbl[key] then
                tempTbl[key] = {}
            end
            v.index = v.pos.x
            table.insert(tempTbl[key], v)
        end

        for k,v in pairs(tempTbl) do
            table.insert(soldireQueueTbl,v)
        end

        local function sortByPosX(a,b)
            return tonumber(a[1].index) > tonumber(b[1].index)
        end
        table.sort( soldireQueueTbl, sortByPosX ) --队列列表封装完毕
        self.soldireNum = #soldiresTotalInfo
        self.count = 0 --计数,当最后一个士兵跑到终点时开始播放攻击动画
        --按列去跑出士兵
        local d_time = 0.1
        for k, v in pairs(soldireQueueTbl) do
            local node = cc.Node:create()
            local delay = cc.DelayTime:create(d_time)
            local fun = cc.CallFunc:create(
            function()          
                createQueue(v)
            end)
            local seq = cc.Sequence:create(delay,fun)
            self.ui.m_soldierBatchNode:runAction(seq)
            d_time = d_time + 0.3
        end
    end
    parseXML()
end

--翻页 0:向左翻 1:向右翻
function TacticalDepMainView:TurnPage(type)
    --放弃使用3D翻页,效果太差。。。
    -- local pageTurn = cc.PageTurn3D:create(3.5, cc.size(50,40),0,-5)
    -- local pageTurn2 = cc.PageTurn3D:create(3.5, cc.size(50,45),1,208)
    local wave = cc.Waves:create(0.75,cc.size(15,12),2,0.5,true,true)
    local scale_to = cc.ScaleTo:create(0.5,-1,1)
    local node_gride = cc.NodeGrid:create()
    node_gride:setTag(255)
    self.ui.m_bookNode:removeChildByTag(255)
    self.ui.m_bookNode:removeChildByTag(254)
    if type == 0 then
        local pic_name = pageSprTbl[self.currentIndex].right
        local pic = CCLoadSprite:createSprite(pic_name)
        pic:setScaleX(-1)
        self.ui.m_bookNode:addChild(pic)
        pic:setPosition(ccp(113,161))
        pic:setTag(254)
    elseif type == 1 then
        local pic_name = pageSprTbl[self.currentIndex].left
        local pic = CCLoadSprite:createSprite(pic_name)
        pic:setScaleX(-1)
        self.ui.m_bookNode:addChild(pic)
        pic:setPosition(ccp(-109,161))
        pic:setTag(254)
    end

    self.ui.m_bookNode:addChild(node_gride)
    node_gride:setPosition(ccp(0,0))
    if nil ~= node_gride then            
        local seq
        local Sprite_right
        local Sprite_left
        local SprName1
        local SprName2
        local func = cc.CallFunc:create(
            function()
                if type == 0 then
                    Sprite_left:setVisible(true)
                else
                    Sprite_left:setVisible(true)
                end
            end
        )
        if type==1 then
            SprName1 = pageSprTbl[self.currentIndex].right
            Sprite_right = CCLoadSprite:createSprite(SprName1)            
            SprName2 = pageSprTbl[self.currentIndex].left
            Sprite_left = CCLoadSprite:createSprite(SprName2)
            Sprite_left:setVisible(false)
            node_gride:addChild(Sprite_right)
            node_gride:addChild(Sprite_left)

            Sprite_left:setPosition(ccp(113,161))
            Sprite_right:setPosition(ccp(-109,161))

            seq = cc.Sequence:create(scale_to,func,wave)                 
        elseif type == 0 then
            SprName1 = pageSprTbl[self.currentIndex].left
            SprName2 = pageSprTbl[self.currentIndex].right
            Sprite_right = CCLoadSprite:createSprite(SprName1)
            Sprite_left = CCLoadSprite:createSprite(SprName2)
            Sprite_left:setPosition(ccp(-109,161))
            Sprite_left:setVisible(false)
            node_gride:addChild(Sprite_right)
            node_gride:addChild(Sprite_left)
            Sprite_right:setPosition(ccp(113,161))
            seq = cc.Sequence:create(scale_to,func,wave)
        end
        node_gride:runAction(seq)
    end
end

function TacticalDepMainView:showAttackAni()
    local sprTbl = self.ui.m_soldierBatchNode:getChildren()
    for index, spr in pairs(sprTbl or {}) do
        spr:showBattleAction()
    end
end

function TacticalDepMainView:SprFadeOut()
    local sprTbl = self.ui.m_soldierBatchNode:getChildren()
    for index, spr in pairs(sprTbl or {}) do
        spr:fadeOutOnMap()
    end
end

--查看详情
function TacticalDepMainView:onClickInfoBtn()
	local view = Drequire("game.TacticalDeploy.TacticalDepTotalPreView"):create(self.AormationId)
    PopupViewController:addPopupView(view)
end


--升级
function TacticalDepMainView:onClickLvUp()
    if self.state then
        if self.state > -1 then
            local view = Drequire("game.TacticalDeploy.TacticalDepUnLockView"):create(self.AormationId)
            PopupViewController:call("addPopupInView", view)
        else
            --未解锁
            CCCommonUtilsForLua:call("flyHint","","",getLang("165135"))
        end
    end
end

--设置防守
function TacticalDepMainView:onClickSetGuard()
    --[[
        if self.state == -1 then
        CCCommonUtilsForLua:call("flyHint","","",getLang("165135"))--未解锁
        elseif self.state == 0 then
            local function confirmFunc ()
                self.ctl:sendSetProtectTacById(self.AormationId)
            end

            YesNoDialog:show(getLang('9700222'), confirmFunc)
        elseif self.state == 1 then         
            local function confirmFunc ()
                self.ctl:cancelProtectTacById(self.AormationId)
            end
            YesNoDialog:show(getLang('9700223'), confirmFunc)
        elseif self.state == 2 then
            --出征中
            CCCommonUtilsForLua:call("flyHint","","",getLang("9700221"))
        end
    ]]    
    local guardId = self.ctl:getGuardAormationId()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(guardId),"aormationId")
    dict:setObject(CCString:create("1"),"type")
    local view = Drequire("game.TacticalDeploy.TacticalDepBattleView"):create(dict)
    PopupViewController:addPopupView(view)
end

function TacticalDepMainView:setGuardFunc(Ref)
    local aormationId = Ref:getCString()
    local currentAorId = self.ctl:getGuardAormationId()
    if aormationId ~= "" and aormationId ~= currentAorId then
        self.ctl:sendSetProtectTacById(aormationId)   
    elseif aormationId == "" and currentAorId ~= "" then
        self.ctl:cancelProtectTacById(currentAorId)
    end
end
--点解解锁
function TacticalDepMainView:onClickUnLock()
    local view = Drequire("game.TacticalDeploy.TacticalDepUnLockAorView"):create(self.AormationId)
    PopupViewController:addPopupView(view)
end

function TacticalDepMainView:onClickSelect1( )
    if self.currentIndex ~= 1 then
        self.currentIndex = 1
        self:TurnPage(1)                
        self:refreshView()
    end
end

function TacticalDepMainView:onClickSelect2( )
	if self.currentIndex ~= 2 then        
        self.currentIndex = 2
        self:TurnPage(0)   
        self:refreshView()
    end
end

--检查是否有可升级的阵法球，加载小红点
function TacticalDepMainView:checkRedTipState()
    self.ui.m_pSprRed:setVisible(false)
    local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_AORMATION)
    if qid ~= QID_MAX then
        return
    end
    local check = false
    --存一下，避免界面刷新导致重复计算问题
    if self.redTipState then        
        local show = self.redTipState[self.currentIndex] or nil
        if nil ~= show then
            self.ui.m_pSprRed:setVisible(show)
            return    
        end
    else
        self.redTipState = {}
    end

    --检查一遍
    if nil == self.AormationInfo then
        return
    end
    local propInfo = self.AormationInfo.propInfo
    for k,v in pairs(propInfo or {}) do        
        local level = v.level
        local armyType = k
        local state = self.ctl:checkRedTipState(self.AormationId,armyType,level)
        if state then
            check = true
            break
        end
    end
    self.redTipState[self.currentIndex] = check
    self.ui.m_pSprRed:setVisible(check)

end

function TacticalDepMainView:setGuardParticle(isShow)
    self.ui["m_nodeBgPar1"]:removeAllChildren()
    if not isShow then
        return
    end
    local tblParticle = {
        {"m_nodeBgPar1","Build_0",0,0},
        {"m_nodeBgPar1","Build_1",0,20},
        {"m_nodeBgPar1","Build_2",3,20},
        {"m_nodeBgPar1","Build_3",0,40}
    }
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"
    for _,parInfo in pairs(tblParticle) do 
        local particle = ParticleController:call("createParticleForLua", plistPath..parInfo[2])
        if particle then
            self.ui[parInfo[1]]:addChild(particle)            
            particle:setPosition(parInfo[3],parInfo[4])
        end
    end
end

function TacticalDepMainView:onClickFAQ()
    FaqHelper:call("showSingleFAQ", "45301")
end

return TacticalDepMainView
