---拔出石中剑 界面
local FestivalActDrawSwordNode = class("FestivalActDrawSwordNode", cc.Layer)
function FestivalActDrawSwordNode:ctor(actId, ccb_ui)
    CCLoadSprite:call("loadDynamicResourceByName","StoneSword_face")
	ccb_ui = ccb_ui or "game.FestivalActivities.SixAnniversary.FestivalActDrawSwordNode_ui"
	Drequire(ccb_ui):create(self, 0)
	self.controller = require("game.FestivalActivities.SixAnniversary.FestivalActDrawSwordCtr").getInstance()
	self.actId = actId
 
end

function FestivalActDrawSwordNode:create(actId, ccb_ui)
	local node = FestivalActDrawSwordNode.new(actId, ccb_ui)
	if node:initNode() then return node end

end

function FestivalActDrawSwordNode:initNode( )

    self.helpDialog = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "help")
    self.ui.m_btnHelp:setVisible(self.helpDialog ~= "")
    
    --spine动画
    local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
   --para1 = "sk_DrawSword.atlas;DrawSword.json;dj01,dj02,dj03;-50,-300"
    local aniData = string.split(para1,";")
    if #aniData > 2 then
        self.aniObj = self:createAnimation(unpack(aniData))
        self.aniName = string.split(aniData[3],",")
        if self.aniObj then
             --裁剪
            local size = self.ui.m_aniNode:getContentSize()
            local clipNode = CCClipNode:call("create", size.width, size.height)
            clipNode = tolua.cast(clipNode, "cc.Node")
            self.ui.m_aniNode:addChild(clipNode)

            clipNode:addChild(self.aniObj)
            self.aniObj:setPosition(cc.p(unpack(string.split(aniData[4],","))))
           
        end
    end
    local para5 =  CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para5")
    --para5 = "671091;671092;671092"
    self.btnDialog = string.split(para5,";")
    self.ui.m_lbDesc:setString( getLang(self.btnDialog[3] or ""))
    ---rewardId
    self.rewardId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
    self:getRewardBack()
    self.controller:reqData(self.actId)
    self.controller:reqRank(self.actId)
	return true
end


function FestivalActDrawSwordNode:refreshUI(ref)
    if ref then
        local tbl = dictToLuaTable(ref)
		
		if tbl.activityId ~= self.actId then return end
    end
  
   

   local actData = self.controller:getData(self.actId)
   if not actData then return end
   --按钮
   self.ui.m_btnDrawSword:setEnabled(actData.isDone == false)
   local btnName = actData.isDone == false and  self.btnDialog[1] or self.btnDialog[2]
   CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDrawSword, getLang(btnName))

   if actData.isDone then
      self.ui.m_nodeNotDone:setVisible(false)
      if self.aniObj then
         self.aniObj:setAnimation(0,  self.aniName[2], false)
      end
      local func = cc.CallFunc:create(function ()
           self.ui.m_lbSucess:setVisible(true)
      end)
      local seq = cc.Sequence:create(cc.DelayTime:create(1),func)
      self.ui.m_lbSucess:runAction(seq)
      return
   end
   --拔剑失败
   if actData.playFailed ~= nil  and actData.playFailed ==  true and self.aniObj and self.aniName[3] then
       self.aniObj:setAnimation(0,  self.aniName[3] , false)
       actData.playFailed = nil
   end
   --道具
   if not self.item then
      self.ui.m_nodeItem:removeAllChildren()
      self.item = LibaoCommonFunc.createItemInfoShow({type = 0,itemId = actData.itemId}, self.ui.m_nodeItem, 70, nil, nil, nil, true)
      self.ui.m_nodeItem:getChildByTag(GOODS_BG_TAG):setVisible(false)
      self.ui.m_lbItemNum:setString(actData.itemNum)
    end

   
   
   local isAllLiang = true
   for i=1,5 do
       local pointData = actData.pointData[i]
       self.ui["m_addBtn"..i]:setEnabled(true)
       self.ui["m_lbName"..i]:setString(getLang(pointData.name))
       local pointStr= i < 4 and "x"..pointData.point or pointData.point.."x"
       self.ui["m_lbNum"..i]:setString(pointStr)
       self.ui["m_sprLiang"..i]:setVisible( pointData.point >= pointData.lightUpNum)
       if pointData.point < pointData.lightUpNum then
        isAllLiang = false
       end
    end
   if isAllLiang and self.aniObj then
      self.aniObj:setAnimation(0,  self.aniName[1], true)
   end
end
function FestivalActDrawSwordNode:refrehFirst()
    -- body
    --第一名展示
    self.ui.m_nodeRank:setVisible(#self.controller.rankData > 0)
    local firstRank = self.controller.rankData[1]
    if firstRank then
        local name = firstRank.name
        if firstRank.allianceName ~= "" then
            name = table.concat({"[",firstRank.allianceName,"]",name})
        end
        self.ui.m_lbName:setString(name)
    end
end
function FestivalActDrawSwordNode:getRewardBack()
    local rwdData = GlobalData:call("getCachedRewardData", self.rewardId)
    rwdData = arrayToLuaTable(rwdData)  
    
    local rewardData = {}
    if rwdData and next(rwdData) ~= nil and #rwdData > 0 then

    	for i,v in ipairs(rwdData) do
    		local data = {}
    		data.quiz = 1
            data.itemId = v.value.id
            data.type = 0
            data.num =   v.value.num
           
            table.insert(rewardData,data)
    	end
       self.ui:setTableViewDataSource("m_listTableView", rewardData)
    else
       GlobalData:call("requestRewardData", self.rewardId)
    end 
end
function FestivalActDrawSwordNode:onAddClick( pSender, event )
    local tag = pSender:getTag()
    if tag > 5  or tag < 1 then return end
    local actData = self.controller:getData(self.actId)
    if not actData then return end
    if actData.itemNum < 1 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102198"))
        return
    end
    if actData.pointData and actData.pointData[tag] then
        if actData.pointData[tag].point >= actData.pointData[tag].limit then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("671090"))
            return
        end
        pSender:setEnabled(false)
        self.controller:reqAddPoint(self.actId,tag - 1)
    end
    
end

function FestivalActDrawSwordNode:onClickBuyBtn()
    local actData = self.controller:getData(self.actId)
    if not actData then return end
    local view = Drequire('game.CommonPopup.ItemGetMethodView'):create(actData.itemId)
    PopupViewController:call('addPopupView', view)
end

function  FestivalActDrawSwordNode:onClickDrawSword()
    self.ui.m_btnDrawSword:setEnabled(false)
    self.controller:reqDrawSword(self.actId)
end
function FestivalActDrawSwordNode:onClickBtnDesc( ... )
    -- body
    local view = Drequire('game.FestivalActivities.FestivalActivitiesExplainView'):create(getLang(self.helpDialog))
    PopupViewController:addPopupView(view)
end
function FestivalActDrawSwordNode:onClickRankBtn()
    -- body
    local view = Drequire('game.FestivalActivities.SixAnniversary.FestivalActFireworkRankView'):create(self.actId,self.controller)
    PopupViewController:addPopupView(view)
end
function FestivalActDrawSwordNode:createAnimation( fileName,josnName)
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = rootPath .. josnName
    local atlas = rootPath .. fileName
  
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
       local animationObj = IFSkeletonAnimation:call("create", json, atlas)
     
      if animationObj then          
       
        return animationObj
      end
    end
  
    return nil
end
function FestivalActDrawSwordNode:onEnter( )
    registerScriptObserver(self, self.refreshUI, "MSG_FESTIVAL_ACTIVITIES_DATA") 
    registerScriptObserver(self, self.refrehFirst, "FestivalActFireworksRank_refresh")	
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_REWARD_DETAIL_BACK")	
end

function FestivalActDrawSwordNode:onExit( )
	unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
    unregisterScriptObserver(self, "FestivalActFireworksRank_refresh")
end




return FestivalActDrawSwordNode