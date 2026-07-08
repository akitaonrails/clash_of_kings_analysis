---欢乐碎碎球 游戏界面
local PVEHitBallView =
class(
    "PVEHitBallView",
    function()
        return PopupBaseView:create()
    end
)
local FestivalActHappyHitBall = class("FestivalActHappyHitBall", cc.Node)
local Utils = Drequire('game.formationTrain.utils.Utils')
function PVEHitBallView:create(ctlInstance)
   
    local view = PVEHitBallView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"PVEHitBallView",0,nil,true, {"onClickClose"})
  
    if view:initView(ctlInstance) then
        return view
    end
end

function PVEHitBallView:initView(ctlInstance)

    self.controller =  ctlInstance
  
    self:addPar()
    self:initConfigData()
    local resKey = self.controller:getResKey()
     
    for i, v in ipairs(self.items) do
        self.ui["m_node"..i]:setVisible( v ~= "")
        local picName =  self.controller.ballsConfig[v].pic or ""
        local pic = CCLoadSprite:createSprite(picName)
        pic:setScale(0.5)
        self.ui["m_nodeitem"..i]:addChild(pic)
        local ani = Utils.createSpine( resKey.."_up")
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

function PVEHitBallView:addPar()
    local params ={}
	params.tblParticles ={"xinjiesuanlizi.plist","xinjiesuanlizi.plist"}
	params.tblPositions = {cc.p(0,0),cc.p(0,-250)}
	params.isCreateNewParNode = true
	params.scale =1
	self.ui.m_nodeLizi:addChild(createParticlesNode(params))
end

--初始化配置数据
function PVEHitBallView:initConfigData()
    self.time = 0 
    local config =  self.controller:getConfig()
    local configs = {"k2","k3","k4","k5"}
   
    self.gameData = {}
    if #configs > 0 then
        for i, v in ipairs(configs) do
            local para = config[v]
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
    self.endTime = tonumber(config.k6)

   
end

--获得当前阶段
function PVEHitBallView:getCurStage(curtime,ballId)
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
function PVEHitBallView:startGame()
    
    for i, v in ipairs(self.items) do
        self.ui["m_lbNum"..i]:setString(self.hitNums[v].num)
    end
    --创建开场spine
    local resKey = self.controller:getResKey()
    local startAni = Utils.createSpine( resKey.."_start","")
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
function PVEHitBallView:endGame()
    unscheduleUpdate(self)
    self:stopAllActions()
    self.controller:reqFinish(self.hitNums)
    local view = Drequire("game.PVE2023.PVEExplore.pveHitBall.PVEHitBallEndView"):create(self.controller)
    PopupViewController:addPopupView(view)
   
end

--更新游戏
function PVEHitBallView:updateGame(dt)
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
function PVEHitBallView:generateBall(ballId,speed)
  
    local itemId = ballId
     --位置 随机
    --local posIndex = math.random(#self.items)
    local toposy = self.ui.m_nodeGame:getContentSize().height
    local data = {callBack = function (ball)
          self:hitBall(ball,itemId)
    end,
    itemId = itemId,pic = self.controller.ballsConfig[itemId].pic, flyTime =  toposy/speed,height = toposy}
    local ball = FestivalActHappyHitBall:create(data)
  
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
function PVEHitBallView:hitBall(ball,itemId)
    self.hitNums[itemId].num = self.hitNums[itemId].num + 1
    local index = self.hitNums[itemId].index
    self.ui["m_lbNum"..index]:setString(self.hitNums[itemId].num)
    if  self.hitNums[itemId].spine then
        self.hitNums[itemId].spine:setAnimation(0, "animation"..index, false) 
    end
    --播动画
    local resKey = self.controller:getResKey()
    local ani = Utils.createSpine( resKey.."_break","")
    if ani then
        local ballParent = ball:getParent()
        ballParent:addChild(ani)
        local size = ball:getContentSize()
        ani:setPosition(ccp(ball:getPositionX() + size.width/2,ball:getPositionY() + size.height/2))
        local aniName = {"animation1","animation3","animation2","animation4"}
        ani:setAnimation(0, aniName[index],false )  
        local function animationCallBack( event )
            ani:removeFromParent()
        end 
        ani:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_COMPLETE)
     end 
end
function PVEHitBallView:onEnter()
    --隐藏跑马灯
   local chatNoticeContainer =  LuaController:call("getChatNoticeContainer")
   if chatNoticeContainer then
      chatNoticeContainer:setVisible(false)
   end
  
    CCCommonUtilsForLua:call("setHardExitEnabled", false)
   registerScriptObserver(self, self.closeUI, "FestivalActHappyHitBallView_close")
  
   
end

function PVEHitBallView:closeUI()
   
    PopupViewController:call("removePopupView", self)
    
end

function PVEHitBallView:onExit()
   unregisterScriptObserver(self, "FestivalActHappyHitBallView_close")
   unscheduleUpdate(self)
   CCCommonUtilsForLua:call("setHardExitEnabled", true)
    --出现跑马灯
   local chatNoticeContainer =  LuaController:call("getChatNoticeContainer")
   if chatNoticeContainer then
      chatNoticeContainer:setVisible(true)
   end

    
end
function PVEHitBallView:onClickClose()
   if self.time > self.endTime then
        --游戏结束
        self:closeUI()
        return
    end
    local data = { desc = "52044957",btnCallBack = function ()
        self:closeUI()
    end,cancelBtnFunc = function ()
       
        scheduleUpdate(self,self.updateGame)
    end}
    local view = Drequire("game.FestivalActivities.SixAnniversary.FestivalActPuzzleRewardTip"):create(data,"FestivalActConfimView.ccbi")
    PopupViewController:call("addPopupView", view)
    
    unscheduleUpdate(self)
   
end



-----------------------FestivalActHappyHitBall 气球cell---------------------
---------------------------------------------------------------------------

function FestivalActHappyHitBall:create(data)
    local view = FestivalActHappyHitBall.new(data)
    utils.getExtendClass( "Template_ui" ):create(view,"FestivalActHappyHitBall.ccbi",0,nil,true,{"onClickBall"})
  
    if view:initView(data) then
        return view
    end
end
function FestivalActHappyHitBall:initView(data)
   self.ui.m_nodeItem:removeAllChildren()
   local pic = CCLoadSprite:createSprite(data.pic)
    pic:setScale(0.8)
   self.ui.m_nodeItem:addChild(pic)
   self.data = data
   --self:flyAction()
   return true
end
function FestivalActHappyHitBall:flyAction()
    local x = self:getPositionX()
    local moveTo  = cc.MoveTo:create(self.data.flyTime, cc.p(x,self.data.height ))
   
    local callFunc = cc.CallFunc:create(function ()
        self:stopAllActions()
        self:removeFromParent()
    end)
    self:runAction(cc.Sequence:create(moveTo,callFunc))
end

function FestivalActHappyHitBall:onClickBall()
 
    if self.data.callBack then
       
        self.data.callBack(self)
    end
    --气球消失
    self:stopAllActions()
    --气球碎掉动画
    self:removeFromParent()
end



return PVEHitBallView
