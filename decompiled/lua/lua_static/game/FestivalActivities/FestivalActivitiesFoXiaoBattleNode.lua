--拂晓作战活动界面
local FestivalActivitiesFoXiaoBattleNode = class("FestivalActivitiesFoXiaoBattleNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesFoXiaoBattleNode_ui"

function FestivalActivitiesFoXiaoBattleNode:ctor(actId, ccb_ui)
	CCLoadSprite:call("loadDynamicResourceByName", "foXiaoBattle_face")
    CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self.controller= require("game.FestivalActivities.FestivalActivitiesFoXiaoBattleCtr").getInstance()
	self:initBase()
	
end

function FestivalActivitiesFoXiaoBattleNode:create(actId, ccb_ui)
	local node = FestivalActivitiesFoXiaoBattleNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesFoXiaoBattleNode:initNode( )
	--dump("override me")	
	return true
end

function FestivalActivitiesFoXiaoBattleNode:initBase()	

		---背景图
	--local bgpic = "ocean_bg.png"
	local bgpic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
	local bg = nil
	if CCLoadSprite:call("getSF",bgpic)  then
		bg = CCLoadSprite:createSprite(bgpic)
	else
		bg = CCLoadSprite:createSprite("activity_ad_beiyong.png")
		bg:setScale(0.85)     
	end
	self.ui.m_bgNode:removeAllChildren()
	self.ui.m_bgNode:addChild(bg)


	 local size = bg:getContentSize()
     local clipNode = CCClipNode:call("create", size.width, size.height)
     clipNode = tolua.cast(clipNode, "cc.Node")

     self.ui.m_aniNode:addChild(clipNode)



	--添加界面效果以及动画
	--local para1 = "sk_battle.atlas|battle.json|idle;explore;exploreSuccess;attack;attackSuccess|245,-200|0.98"
	local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
	local aniStr = string.split(para1,"|")
	if #aniStr > 2 then
	
		
		self.animation = self:createAnimation(aniStr[1],aniStr[2])
		if self.animation then
			self.aniName = string.split(aniStr[3],";")	
			clipNode:addChild(self.animation)		
			local pos = string.split(aniStr[4],",")
			if #pos > 1 then
				self.animation:setPosition(cc.p(tonumber(pos[1]),tonumber(pos[2])))
			end
			if  aniStr[5] then
				self.animation:setScale(tonumber( aniStr[5]))

			end
			 local function animationCallBack( event )
	             	
	             	 if  event ~= nil and  self.aniName[ self.controller.state] and event.animation == self.aniName[ self.controller.state] then
	             	 	 if event.type == "complete" then
	                        -----动作
	                        if self.controller.state == 2 then
	                        	--搜索动画播完
	                        	self.controller:reqExplore(self.actId)

	                        elseif self.controller.state == 4 then
	                        	--攻击动画播完
	                        	self.controller:reqAttack(self.actId)
	                        	self.ui.m_btnAttack:setEnabled(true)
	                        end
						 end
	             	end   
	             end 
	      	 self.animation:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_COMPLETE)
					
		end
	end  


    self.desc = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "help")
    --self.desc = "670826"
    self.controller:reqData(self.actId)
end


function FestivalActivitiesFoXiaoBattleNode:refreshUI()
	   
   --self:showTableview()
		----消耗道具 
   self.ui.m_picNode:removeAllChildren()
   local data = {}
   data.itemId = self.controller.itemId
   data.type = 0		  
   LibaoCommonFunc.createItemInfoShow(data, self.ui.m_picNode, 70, nil, nil, nil, true) 
   self.ui.m_picNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
  
   self.ui.m_lbLeftShare:setString(getLang("670827")..math.max(self.controller.sharedLimit - self.controller.sharedNum,0))
   
  self.ui.m_btnAttack:setVisible(self.controller.state >= 3 and self.controller.state < 5)
  self.ui.m_btnUse:setVisible(self.controller.state < 3 or self.controller.state == 5)
  self.ui.m_btnAttack:setEnabled(true)
   self.ui.m_btnUse:setEnabled(true)

 local itemCount = getToolCount(self.controller.itemId)
  self.ui.m_lbItemNum:setString(itemCount)


  self.ui.m_btnShare:setEnabled( itemCount > 0  and self.controller.sharedLimit > self.controller.sharedNum)
 
 if self.controller.isNotPlayAnimation == false then
 	self:playAnimation(self.controller.state)
 end
  
end

function FestivalActivitiesFoXiaoBattleNode:showTableview()
    local data = self.controller.rewardIdsList	
    --dump(data,"data-------")
    if next(data) == nil then return end
   
  
    local cell = Drequire("game.FestivalActivities.FestivalActivitiesFoXiaoBattleCell")
   
        local listViewSize = self.ui.m_listNode:getContentSize()

        local function touchFunc(cell)
            cell:touchFunc()


        end

	    local function createFunc(index)  
             
         
            return cell:create(data[index+1])
           
	       
	    end

		local function refreshFunc(cell, index)	  
			
	    	cell:refreshCell(data[index+1],index)           
	    end

	    local function cellSizeFunc(view, index)
	    	local item = data[index+1]
            
            return item.title ~=nil and cc.size(240,35) or  cc.size(240,65)
             
	    end

	    local function numFunc()
			
	        return #data
	    end

	    self.ui.m_listNode:removeAllChildren()
	   -- if  not self.m_tableView then
             self.m_tableView = require("game.utility.TableViewExt").new({
	            size        = listViewSize,
	            direction   = kCCScrollViewDirectionVertical,
	            createFunc  = createFunc,
	            refreshFunc = refreshFunc,
	            numFunc     = numFunc,
	            cellSizeFunc = cellSizeFunc,
	            touchFunc = touchFunc
	        })
	     self.ui.m_listNode:addChild(self.m_tableView)  
	    --end

	    --self.m_tableView:reloadData()

	        
   
end


function FestivalActivitiesFoXiaoBattleNode:createAnimation( fileName,jsonName)
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. jsonName
	local atlas = rootPath .. fileName	
	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		 local animationObj = IFSkeletonAnimation:call("create", json, atlas)		
		if animationObj then			
			return animationObj
		end
	end
	return nil
end

function FestivalActivitiesFoXiaoBattleNode:playAnimation( state )
	-- body
	--state 0 ：初始状态   1：点击搜索   2 搜索成功，攻击状态    3 点击攻击     4 攻击成功
	if self.animation and self.aniName[tonumber(state)]then
		self.animation:setAnimation(0, self.aniName[state]  , false)		
	end
end


function FestivalActivitiesFoXiaoBattleNode:onEnter()
	registerScriptObserver(self,self.refreshUI,"FestivalActivitiesFoXiaoBattleNode_refreshui")
	registerScriptObserver(self,self.showTableview,"FestivalActivitiesFoXiaoBattleNode_refreshTbl")
	registerScriptObserver(self, self.paySuccess, PAYMENT_COMMAND_RETURN)
end

function FestivalActivitiesFoXiaoBattleNode:onExit()	
	unregisterScriptObserver(self,"FestivalActivitiesFoXiaoBattleNode_refreshui")	
	unregisterScriptObserver(self,"FestivalActivitiesFoXiaoBattleNode_refreshTbl")	
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end




function FestivalActivitiesFoXiaoBattleNode:onClickHelp()
	
	if  self.desc ~= "" then
		local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang( self.desc))
	PopupViewController:addPopupView(view)
	end
	
end
function FestivalActivitiesFoXiaoBattleNode:paySuccess(ref)
	local id = ref and ref:getCString()
	if not id  then return end

	local para3= CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para3")
	local payIds = string.split(para3,",")
    for i = 1, #payIds do
		if id == payIds[i] then
			local itemCount = getToolCount(self.controller.itemId)
			self.ui.m_lbItemNum:setString(itemCount)
			self.ui.m_btnShare:setEnabled( itemCount > 0  and self.controller.sharedLimit > self.controller.sharedNum)
			break
		end
	end
 
end

function FestivalActivitiesFoXiaoBattleNode:onClickGetMore( )
	
    if self.controller.itemId  then 
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.controller.itemId )
		PopupViewController:call("addPopupView", view)
	end
end
function FestivalActivitiesFoXiaoBattleNode:onClickExplore()

    if getToolCount(self.controller.itemId) <= 0 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("102198"))
		return
	end
	 --self.controller:reqExplore(self.actId)
	 self.ui.m_btnUse:setEnabled(false)
     self.controller.state = 2
     self:playAnimation(self.controller.state)
end
function FestivalActivitiesFoXiaoBattleNode:onClickAttack( ... )
	-- body

	--self.controller:reqAttack(self.actId)
	if self.controller:getIsRewardPoolEmpty() then
		 CCCommonUtilsForLua:call("flyHint", "", "", getLang("670861"))
		return
	end
	 self.ui.m_btnAttack:setEnabled(false)
     self.controller.state = 4
     self:playAnimation(self.controller.state)

end

function FestivalActivitiesFoXiaoBattleNode:onClickShare()
    
   if getToolCount(self.controller.itemId) <= 0 then
   	    CCCommonUtilsForLua:call("flyHint", "", "", getLang("102198"))
		return
   end
   if self.controller.sharedLimit <= self.controller.sharedNum then
   	   CCCommonUtilsForLua:call("flyHint", "", "", getLang("169948"))
   	   return
   end

	
	local function confirm()
	    self.controller:reqShare(self.actId)
		
	end
	YesNoDialog:show(getLang("670822"), confirm) 
end

return FestivalActivitiesFoXiaoBattleNode