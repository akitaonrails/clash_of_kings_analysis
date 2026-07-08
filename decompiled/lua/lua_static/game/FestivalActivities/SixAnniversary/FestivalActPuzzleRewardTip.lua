--一个提示的界面 
--包含标题,图片 文字说明，奖励 ，确定按钮 关闭按钮
--可更换ccbi
local FestivalActPuzzleRewardTip = class("FestivalActPuzzleRewardTip", function( )
	  return PopupBaseView:create()
end)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function FestivalActPuzzleRewardTip:ctor(data, ccbi)

    self.data = data   
end

function FestivalActPuzzleRewardTip:create(data, ccbi)
	ccbi = ccbi or "FestivalActPuzzleRewardTip"
	local view = FestivalActPuzzleRewardTip.new(data)
	utils.getExtendClass( "Template_ui" ):create(view,ccbi,0,nil,true, {"onClickOKBtn","onClickClose","onClickBtnTip"})
	if view:initNode() then return view end
end

function FestivalActPuzzleRewardTip:initNode( )
    registerTouchHandler(self)	  
    if not self.data then
    	return false
	end
	--dump(self.data,"FestivalActPuzzleRewardTip---")
    local  data = self.data
	if  data.title then
		self.ui.m_lbTitle:setString(getLang(data.title))
	end
	if data.pic then
		self.ui.m_nodePic:removeAllChildren()
		local pic = CCLoadSprite:call("createSprite",data.pic)
		self.ui.m_nodePic:addChild(pic)
		if data.num  then
            local size = pic:getContentSize()

		    local labelBg = CCLoadSprite:call("createSprite",data.numBg or "title_bg.png")
            labelBg:setAnchorPoint(1, 0)
            self.ui.m_nodePic:addChild(labelBg)
            labelBg:setPosition(cc.p(size.width/2-2,- size.height/2))

           local itemNumLabel = cc.Label:createWithSystemFont("x"..data.num, "Helvetica", 18, cc.size(0,0))
           itemNumLabel:setAnchorPoint(1, 0.5)
           --itemNumLabel:setColor(cc.c3b(108,108,108))
           labelBg:addChild( itemNumLabel)
           local bgSize = labelBg:getContentSize()
           itemNumLabel:setPosition(cc.p(bgSize.width*0.95,bgSize.height/2))
		end
		
		
	end
	if data.desc then
		self.ui.m_lbDesc:setString(getLang(data.desc))
	end
	if data.descText then
		self.ui.m_lbDescText:setString(data.descText)
	end

	if self.ui.m_btn1 then
		local okName = data.btnName and getLang(data.btnName) or getLang("190015")
	    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn1,okName)
	end
	if self.ui.m_btn2 then
		local cancelName = data.btn2Name and getLang(data.btn2Name) or getLang("108532")
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn2, cancelName)
	end
	
  
	
	

	if data.isBtnEnabled ~= nil then
		self.ui.m_btn1:setEnabled(data.isBtnEnabled)
	end

    if data.rewardId then
      

    	TableViewSmoker:createView(self.ui, "m_nodeTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
	end
	if data.itemData then
		self.ui.m_nodePic:removeAllChildren()
        LibaoCommonFunc.createItemInfoShow(data.itemData, self.ui.m_nodePic, data.itemData.size or 76, nil, nil, nil, true)
		self.ui.m_lbNum:setString(data.itemData.num or "")
		if data.itemData.color then
			self.ui.m_lbNum:setColor(data.itemData.color)
		end
	end
    --今日不再提示
	if data.localTip then
		self.ui.m_nodeCheckTip:setVisible(true)
		self.ui.m_lbCheck:setString(getLang("169809"))
	end
	self:getRewardBack()	
	return true
end

function FestivalActPuzzleRewardTip:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		return true
	end
	return false
end


function FestivalActPuzzleRewardTip:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		self:onClickClose()
	end
end

function FestivalActPuzzleRewardTip:onClickOKBtn( ... )
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	self:retain()
	self:removePop()
	if self.data.btnCallBack then
		self.data.btnCallBack()
    end
    self:release()
end 

function FestivalActPuzzleRewardTip:getRewardBack()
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

function FestivalActPuzzleRewardTip:onEnter( ... )
	-- body	
	registerScriptObserver(self, self.getRewardBack, 'MSG_GET_REWARD_DETAIL_BACK')   
end
function FestivalActPuzzleRewardTip:onExit( ... )
	-- body
	 registerScriptObserver(self, 'MSG_GET_REWARD_DETAIL_BACK')
end
function FestivalActPuzzleRewardTip:onClickClose( ... )
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	self:retain()
	self:removePop()
	if self.data.cancelBtnFunc then
		self.data.cancelBtnFunc()
    end
    self:release()
end
function FestivalActPuzzleRewardTip:removePop()
	if self.data.localTip then
		local isVisible = self.ui.m_sprTip:isVisible()
		local value = isVisible == true and getTimeStamp() or 0
		CCUserDefault:sharedUserDefault():setIntegerForKey(self.data.localTip, value)

	end
    PopupViewController:call("removePopupView", self)
	
end
function FestivalActPuzzleRewardTip:onClickBtnTip()
	if self.data.localTip then
    	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
		local isVisible = self.ui.m_sprTip:isVisible()
		self.ui.m_sprTip:setVisible(not isVisible)
	end
	
end

return FestivalActPuzzleRewardTip