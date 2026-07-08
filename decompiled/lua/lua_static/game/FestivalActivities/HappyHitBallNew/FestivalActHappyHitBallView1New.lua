---欢乐碎碎球 游戏界面
local FestivalActHappyHitBallView1New =
class(
    "FestivalActHappyHitBallView1New",
    function()
        return PopupBaseView:create()
    end
)
local FestivalActHappyHitBallNew = class("FestivalActHappyHitBallNew", cc.Node)

function FestivalActHappyHitBallView1New:create(actId)
    CCLoadSprite:call("loadDynamicResourceByName", "HappyHitBall_new_face")
    local view = FestivalActHappyHitBallView1New.new()

    Drequire("game.FestivalActivities.HappyHitBallNew.FestivalActHappyHitBallViewNew_ui"):create(view, 1)
    if view:initView(actId) then
        return view
    end
end

function FestivalActHappyHitBallView1New:initView(actId)

    self.controller = require("game.FestivalActivities.HappyHitBallNew.FestivalActHappyHitBallCtrNew").getInstance()
    self.actId = actId
    self:addPar()
    self:initConfigData()
    for i, v in ipairs(self.items) do
        self.ui["m_node"..i]:setVisible( v ~= "")
        local picName =  self.controller.ballsConfig[v].pic or ""
        local pic = CCLoadSprite:createSprite(picName)
        pic:setScale(0.5)
        self.ui["m_nodeitem"..i]:addChild(pic)
        local ani =  self:createAnimation("sk_HappyHitBall_new_up.atlas","HappyHitBall_new_up.json","")
        if ani then
            self.ui["m_nodeitem"..i]:addChild(ani)
            self.hitNums[v].spine = ani
            ani:setScale(0.7)
        end
        self.ui["m_lbNum"..i]:setString(0)
    end
   
    self.ui.m_lbTime:setString(CC_SECTOA(self.endTime))
    self:startGame()
    return true
end

function FestivalActHappyHitBallView1New:addPar()
    local params ={}
	params.tblParticles ={"xinjiesuanlizi.plist","xinjiesuanlizi.plist"}
	params.tblPositions = {cc.p(0,0),cc.p(0,-250)}
	params.isCreateNewParNode = true
	params.scale =1
	self.ui.m_nodeLizi:addChild(createParticlesNode(params))
end

--初始化配置数据
function FestivalActHappyHitBallView1New:initConfigData()
    self.time = 0 
    local para7 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para7")
    --para7 = "para4;para5;para6;para7"
    local configs = para7 == "" and {} or string.split(para7,";")
   
    self.gameData = {}
    if #configs > 0 then
        for i, v in ipairs(configs) do
            local para = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, v)
            local temp = string.split(para,":")
            if not  self.gameData[temp[1]] then
                self.gameData[temp[1]] = {}
            end
            local temp1 = string.split(temp[2],"|")
            for i, v in ipairs(temp1) do
                local str = string.split(v,";")
                local timeStr = string.split(str[1],"-")
                local generateBallStr = string.split(str[3],",") -- 生产气球速度
                local speed = tonumber(str[2]) --气球运行速度
                local data = {time =  {min = tonumber(timeStr[1]),max = tonumber(timeStr[2])},generateBallSP = tonumber(generateBallStr[1])/tonumber(generateBallStr[2]),speed = speed}
                table.insert(self.gameData[temp[1]],data)
               
            end
        end
    end
    self.items = self.controller.ballIds
    --点击数目
    self.hitNums = {}
    for i, v in ipairs(self.items) do
        self.hitNums[v] = {index = i,num = 0}
    end
    --游戏时间
    local para8 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para8")
   -- para8 = "10"
    self.endTime = tonumber(para8)

   
end

--获得当前阶段
function FestivalActHappyHitBallView1New:getCurStage(curtime,ballId)
    local gameData = self.gameData[ballId]
    if not gameData then 
        return 0
    end
    local len = #gameData
    
    for i, v in ipairs( gameData) do
        local time = v.time
        if i == len and curtime == time.max then
           return len
        end
        if curtime >=  time.min and curtime < time.max then
            return i
        end
        
    end
    return 0
end

--开始游戏
function FestivalActHappyHitBallView1New:startGame()
    
    for i, v in ipairs(self.items) do
        self.ui["m_lbNum"..i]:setString(self.hitNums[v].num)
    end
    --创建开场spine
    local startAni =  self:createAnimation("sk_HappyHitBall_new_start.atlas","HappyHitBall_new_start.json","")
    if startAni then
        self.ui.m_nodeStart:addChild(startAni)
        
        startAni:setAnimation(0, "animation", true)       
        local function animationCallBack( event )
            self.ui.m_nodeStart:setVisible(false)
            scheduleUpdate(self,self.updateGame)
           
        end 
        startAni:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_COMPLETE)
    else
        self.ui.m_nodeStart:setVisible(false)
        scheduleUpdate(self,self.updateGame)
    end
end
--游戏结束
function FestivalActHappyHitBallView1New:endGame()
    unscheduleUpdate(self)
    self:stopAllActions()
    self.controller:reqFinish(self.hitNums)
    local view = Drequire("game.FestivalActivities.HappyHitBallNew.FestivalActHappyHitBallEndViewNew"):create()
    PopupViewController:addPopupView(view)
   
end

--更新游戏
function FestivalActHappyHitBallView1New:updateGame(dt)
    self.time =  self.time + dt
   if self.time > self.endTime then
         --游戏结束
        self:endGame()
        return
    end
    local leftTime = self.endTime - self.time
    self.ui.m_lbTime:setString(CC_SECTOA(leftTime))
    for k, v in pairs(self.gameData) do
        local stage = self:getCurStage(self.time,k)
        if not v.lastStage then
            v.lastStage = 0
        end
        if stage ~= v.lastStage then
            v.nextBallTime = self.time
            v.lastStage = stage
        end
        if stage > 0 then
            local stageData = v[stage]
            local speed = stageData.speed
            local generateTime = stageData.generateBallSP
            if self.time >= v.nextBallTime then
                --生产气球
                v.nextBallTime  = v.nextBallTime + generateTime
                self:generateBall(k,speed)
            end
        end
    end
end
--生产气球
function FestivalActHappyHitBallView1New:generateBall(ballId,speed)
  
    local itemId = ballId
     --位置 随机
    --local posIndex = math.random(#self.items)
    local toposy = self.ui.m_nodeGame:getContentSize().height
    local data = {callBack = function (ball)
          self:hitBall(ball,itemId)
    end,
    itemId = itemId,pic = self.controller.ballsConfig[itemId].pic, flyTime =  toposy/speed,height = toposy}
    local ball = FestivalActHappyHitBallNew:create(data)
  
    --self.ui["m_nodeBall"..posIndex]:addChild(ball)
    self.ui.m_nodeGame:addChild(ball)
    --位置还可以在随机一层
    local ballSize = ball:getContentSize()
   -- local  x = math.random(0,ballSize.width*0.8)
    local  x = math.random(0,640-ballSize.width)
    local y = -math.random(ballSize.height,ballSize.height*2)
 
    ball:setPosition(ccp(x,y))
    ball:flyAction()

end
--点击气球
function FestivalActHappyHitBallView1New:hitBall(ball,itemId)
    self.hitNums[itemId].num = self.hitNums[itemId].num + 1
    local index = self.hitNums[itemId].index
    self.ui["m_lbNum"..index]:setString(self.hitNums[itemId].num)
    if  self.hitNums[itemId].spine then
        self.hitNums[itemId].spine:setAnimation(0, "animation"..index, false) 
    end
    --播动画
     local ani =  self:createAnimation("sk_HappyHitBall_new_break.atlas","HappyHitBall_new_break.json","")
     if ani then
         local ballParent = ball:getParent()
         ballParent:addChild(ani)
         local size = ball:getContentSize()
         ani:setPosition(ccp(ball:getPositionX() + size.width/2,ball:getPositionY() + size.height/2))
         local aniName = {"animation1_blue","animation2_pine","animation3_yellow","animation4_orange"}
         ani:setAnimation(0, aniName[index],false )  
         local function animationCallBack( event )
             ani:removeFromParent()
         end 
         ani:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_COMPLETE)
     end 
end
function FestivalActHappyHitBallView1New:onEnter()
    --隐藏跑马灯
   local chatNoticeContainer =  LuaController:call("getChatNoticeContainer")
   if chatNoticeContainer then
      chatNoticeContainer:setVisible(false)
   end
  
    CCCommonUtilsForLua:call("setHardExitEnabled", false)
   registerScriptObserver(self, self.closeUI, "FestivalActHappyHitBallView_close")
  
   
end

function FestivalActHappyHitBallView1New:closeUI()
   
    PopupViewController:call("removePopupView", self)
    
end

function FestivalActHappyHitBallView1New:onExit()
   unregisterScriptObserver(self, "FestivalActHappyHitBallView_close")
   unscheduleUpdate(self)
   CCCommonUtilsForLua:call("setHardExitEnabled", true)
    --出现跑马灯
   local chatNoticeContainer =  LuaController:call("getChatNoticeContainer")
   if chatNoticeContainer then
      chatNoticeContainer:setVisible(true)
   end

    
end


function FestivalActHappyHitBallView1New:createAnimation( fileName,jsonName,name)
    --添加界面效果以及动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = rootPath .. jsonName
    local atlas = rootPath .. fileName
    
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
         local animationObj = IFSkeletonAnimation:call("create", json, atlas)       
        if animationObj then
           -- animationObj:setAnimation(0, name, true)           
            return animationObj
        end
    end
    return nil
end



function FestivalActHappyHitBallView1New:onClickClose()
   if self.time > self.endTime then
        --游戏结束
        PopupViewController:call("removePopupView", self)
        return
    end
    local data = { desc = "52044957",btnCallBack = function ()
        CCSafeNotificationCenter:postNotification("FestivalActHappyHitBallView_close")
    end,cancelBtnFunc = function ()
       
        scheduleUpdate(self,self.updateGame)
    end}
    local view = Drequire("game.FestivalActivities.SixAnniversary.FestivalActPuzzleRewardTip"):create(data,"FestivalActConfimView.ccbi")
    PopupViewController:call("addPopupView", view)
    
    unscheduleUpdate(self)
   
end



-----------------------FestivalActHappyHitBallNew 气球cell---------------------
---------------------------------------------------------------------------

function FestivalActHappyHitBallNew:create(data)
    local view = FestivalActHappyHitBallNew.new(data)
    utils.getExtendClass( "Template_ui" ):create(view,"FestivalActHappyHitBallNew.ccbi",0,nil,true,{"onClickBall"})
  
    if view:initView(data) then
        return view
    end
end
function FestivalActHappyHitBallNew:initView(data)
   self.ui.m_nodeItem:removeAllChildren()
   local pic = CCLoadSprite:createSprite(data.pic)
    pic:setScale(0.8)
   self.ui.m_nodeItem:addChild(pic)
   self.data = data
   --self:flyAction()
   return true
end
function FestivalActHappyHitBallNew:flyAction()
    local x = self:getPositionX()
    local moveTo  = cc.MoveTo:create(self.data.flyTime, cc.p(x,self.data.height ))
   
    local callFunc = cc.CallFunc:create(function ()
        self:stopAllActions()
        self:removeFromParent()
    end)
    self:runAction(cc.Sequence:create(moveTo,callFunc))
end

function FestivalActHappyHitBallNew:onClickBall()
 
    if self.data.callBack then
       
        self.data.callBack(self)
    end
    --气球消失
    self:stopAllActions()
    --气球碎掉动画
    self:removeFromParent()
end



return FestivalActHappyHitBallView1New
