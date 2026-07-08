local FestivalActMakeMoonCakeCell = class("FestivalActMakeMoonCakeCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)





function FestivalActMakeMoonCakeCell:create()
	local cell = FestivalActMakeMoonCakeCell.new()
    Drequire("game.FestivalActivities.moonCakeDay.FestivalActMakeMoonCakeCell_ui"):create(cell)
    return cell	
end
	
function FestivalActMakeMoonCakeCell:ctor()
    self.controller = require("game.FestivalActivities.moonCakeDay.FestivalActMakeMoonCakeCtr").getInstance()
	
end


function FestivalActMakeMoonCakeCell:refreshCell(info , idx)
 
	self.info =  info
   self.isShowRewardView  = false
   self.idx = idx
  	---不可制作
  CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprBg, info.state == 0)
  	 
 

	self.ui.m_btnMake:setEnabled(info.state == 2)

	self.ui.m_nodeItem:removeAllChildren()
	LibaoCommonFunc.createItemInfoShow(info.item, self.ui.m_nodeItem, 50, nil, nil, nil, true)

   local itemBg = self.ui.m_nodeItem:getChildByTag(GOODS_BG_TAG)
  if itemBg then
    itemBg:setVisible(fasle)
  end

	self.ui.m_lbNum:setString(info.item.num .. "/"..info.needItem)

    self.ui.m_lbNum:setColor(info.item.num < info.needItem and ccc3(255, 0, 0) or  ccc3(234, 238, 165))



    self.ui.m_nodeMoonCake:removeAllChildren()
	LibaoCommonFunc.createItemInfoShow(info.mooncake, self.ui.m_nodeMoonCake, 256, nil, nil, nil, true)
  local moonBg = self.ui.m_nodeMoonCake:getChildByTag(GOODS_BG_TAG)
  if moonBg then
    moonBg:setVisible(fasle)
  end
  --截取前10个字符显示
   local str = CCCommonUtilsForLua:call("timeStampToUTCDate", info.time/1000)
   if string.len(str) >10 then        
      self.ui.m_lbTime:setString(string.sub(str,1,10))
   end
  
    self.ui.m_lbName:setString(info.name)


   ---刷新宝箱
 
    self.ui.m_sprBox:setVisible(info.state ~= 3 )
    self.ui.m_sprBoxOpen:setVisible(info.state == 3 )
    self.ui.m_btnBox:setEnabled(info.state < 3)
  

	

    

end
function FestivalActMakeMoonCakeCell:createAnimation( ... )
 	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"

	local json = rootPath .. "openBox.json"
	local atlas = rootPath .. "sk_openBox.atlas"

	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		 local animationObj = IFSkeletonAnimation:call("create", json, atlas)
		 dump(animationObj,"RamadanMainView:createAnimation")
		if animationObj then          
			animationObj:setAnimation(0, "start", true)
			self.ui.m_nodeAni:addChild(animationObj)

			 local function animationCallBack( event )
             	 dump(event,"event------")
             	 if  event ~= nil and  event.animation == "start" then
             	 	 if event.type == "complete" then
                        animationObj:setAnimation(0, "loop", true)               
                        
             	 	    createTableFlyReward(self.controller.allRewards)

             	 	     self.ui.m_nodeAni:removeAllChildren()
                     self.controller:updateAfterMakeDayData(self.idx +1)
             	 	    --self:refreshCell(self.info)
                    CCSafeNotificationCenter:postNotification("FestivalActMakeMoonCake_refresh")
             	 	 end           	 	
             	 	
            		
            	end   
             end 
			 animationObj:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_COMPLETE)
			
		end
	end

 end



function FestivalActMakeMoonCakeCell:onClickMakeBtn()
  
  --self:palyAnimation()

    --月饼馅的数量
  self.ui.m_btnMake:setEnabled(fasle)
   self.controller:reqMakeMoonCake()
  
     
end
function FestivalActMakeMoonCakeCell:onClickBox()
    self.isShowRewardView  = true
    self:showRwdGetView()
end

function FestivalActMakeMoonCakeCell:showRwdGetView()

  local data = GlobalData:call("getCachedRewardData",  self.info.rewardId)
  dump(data,"FestivalActMakeMoonCakeCell-onClickBox--")

  if data == nil and self.isShowRewardView ==true then
     ---请求数据
     GlobalData:call("requestRewardData", self.info.rewardId)

  else
      rwdData = arrayToLuaTable(data)
      if #rwdData > 0 and self.isShowRewardView == true then
           Drequire("game.CommonPopup.RewardShowAndGetView")
           local view =  RewardShowAndGetView.create(rwdData, getLang("102139"))
           if view then
               PopupViewController:call("addPopupView", view)              
           end
            self.isShowRewardView  = false
      end
   
    
  end
 
end




function FestivalActMakeMoonCakeCell:palyAnimation( ... )
   if self.info.state > 0 then
   	   self:createAnimation()
   end 
end



function FestivalActMakeMoonCakeCell:onEnter()
    registerScriptObserver(self, self.palyAnimation, "FestivalActMakeMoonCake_makeFinish")
    registerScriptObserver(self, self.showRwdGetView, MSG_GET_REWARD_DETAIL_BACK)
end

function FestivalActMakeMoonCakeCell:onExit()	
    unregisterScriptObserver(self, "FestivalActMakeMoonCake_makeFinish")
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end







return FestivalActMakeMoonCakeCell