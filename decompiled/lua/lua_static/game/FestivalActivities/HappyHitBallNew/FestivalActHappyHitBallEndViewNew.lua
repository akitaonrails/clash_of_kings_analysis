---欢乐碎碎球 结算界面
local FestivalActHappyHitBallEndViewNew = class("FestivalActHappyHitBallEndViewNew", function( )
	  return PopupBaseView:create()
end)


function FestivalActHappyHitBallEndViewNew:ctor()
     self.controller = require("game.FestivalActivities.HappyHitBallNew.FestivalActHappyHitBallCtrNew").getInstance() 
end

function FestivalActHappyHitBallEndViewNew:create()
	
	local view = FestivalActHappyHitBallEndViewNew.new()
	Drequire("game.FestivalActivities.HappyHitBallNew.FestivalActHappyHitBallEndViewNew_ui"):create(view, 0)

	if view:initNode() then return view end
end

function FestivalActHappyHitBallEndViewNew:initNode( )
	--registerTouchHandler(self)
	local ani =  self:createAnimation("sk_HappyHitBall_new_result.atlas","HappyHitBall_new_result.json","animation")
    if ani then
        self.ui.m_nodeAni:addChild(ani)
    end 
	local params ={}
	params.tblParticles ={"xinjiesuanlizi.plist"}
	params.tblPositions = {cc.p(0,0)}
	params.isCreateNewParNode = true
	params.scale =1
	self.ui.m_nodeLizi:addChild(createParticlesNode(params))
    --self:getRewardBack()	
	return true
end
function FestivalActHappyHitBallEndViewNew:refreshUI()
	local rewards = {}
	local result = self.controller.results
	if result.reward and next(result.reward)~= nil then
		for i, v in ipairs( result.reward) do
			local index = math.ceil(i / 5) 
			if not rewards[index] then
				rewards[index] = {}
			end
			
			table.insert(rewards[index],v)
		end
	end
	
    for i = 1,4 do
		local ballid = self.controller.ballIds[i]
		self.ui["m_node"..i]:setVisible(ballid ~= nil)
	   if ballid then
			local pic = CCLoadSprite:createSprite(self.controller.ballsConfig[ballid].pic)
			pic:setScale(0.5)
			self.ui["m_nodeitem"..i]:addChild(pic)
			self.ui["m_lbNum"..i]:setString(result.infoDic.balls[ballid])
		end
	end
	
	if #rewards > 0 then
		self.ui:setTableViewDataSource("m_listTableView", rewards)
    end

end

function FestivalActHappyHitBallEndViewNew:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		return true
	end
	return false
end


function FestivalActHappyHitBallEndViewNew:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		  PopupViewController:call("removePopupView", self)
	end
end

function FestivalActHappyHitBallEndViewNew:onClickClose( ... )
	if self.controller.results and self.controller.results.reward  and #self.controller.results.reward > 0 then
		createTableFlyReward(self.controller.results.reward )
	end
    CCSafeNotificationCenter:postNotification("FestivalActHappyHitBallView_close")

	PopupViewController:call("removePopupView", self)
    self.controller.results = {}
end 

function FestivalActHappyHitBallEndViewNew:getRewardBack()
	if not self.data then return end
	if not self.data.rewardId or  self.data.rewardId == "" then return end

	local rwdData = GlobalData:call("getCachedRewardData", self.data.rewardId)


    rwdData = arrayToLuaTable(rwdData)   
  
    if rwdData and #rwdData > 0 then
    	local rewardData = {}
	   for i=1,#rwdData do
	       local data = {}
	       data.itemId = rwdData[i].value.id
		   data.type =  rwdData[i].type 
		   data.num =   rwdData[i].value.num
		   data.quiz = 1
	       table.insert(rewardData,data)   

	   end
	   TableViewSmoker:refreshTableView(self.ui, "m_nodeTableView", rewardData)
	   self.ui.m_nodeTableView:setTouchEnabled(#rwdData > 5)
       --self.ui:setTableViewDataSource("m_listTableView", rewardData)
    else
        GlobalData:call("checkAndRequestRewardData", self.data.rewardId)
    end   

end
function FestivalActHappyHitBallEndViewNew:createAnimation( fileName,jsonName,name)
    --添加界面效果以及动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = rootPath .. jsonName
    local atlas = rootPath .. fileName
    
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
         local animationObj = IFSkeletonAnimation:call("create", json, atlas)       
        if animationObj then
            animationObj:setAnimation(0, name, true)           
            return animationObj
        end
    end
    return nil
end


function FestivalActHappyHitBallEndViewNew:onEnter( ... )
	-- body	
	--registerScriptObserver(self, self.getRewardBack, 'MSG_GET_REWARD_DETAIL_BACK')   
	registerScriptObserver(self, self.refreshUI, "FestivalActHappyHitBallEndView_new_refresh")
end
function FestivalActHappyHitBallEndViewNew:onExit( ... )
	-- body
	 --unregisterScriptObserver(self, 'MSG_GET_REWARD_DETAIL_BACK')
	 unregisterScriptObserver(self, "FestivalActHappyHitBallEndView_new_refresh")
end

return FestivalActHappyHitBallEndViewNew
