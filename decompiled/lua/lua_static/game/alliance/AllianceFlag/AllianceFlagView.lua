--联盟旗帜 新
local superClass =  Drequire("game.alliance.AllianceFlag.AllianceCheckView")
local AllianceFlagView = class("AllianceFlagView", superClass)
local AllianceFlagMgrInst = require("game.alliance.AllianceFlag.AllianceFlagMgr").getInstance()

function AllianceFlagView:create(data)

	CCLoadSprite:call("doResourceByCommonIndex",205, true)
    local view = AllianceFlagView.new()
    Drequire("game.alliance.AllianceFlag.AllianceFlagView_ui"):create(view, 0)
    if view:initView(data) then return view end
end
function AllianceFlagView:ctor()
	
	 self.curTag  = 1
	 self.selectIndex = {1,1}
end

function AllianceFlagView:onBtnClick(pSender, event)
     local tag = pSender:getTag()
     if tag < 1 or tag > 2 then return end
     if self.curTag ~= tag then
     	self.curTag = tag
     	self:refreshUI()
     end

end


function AllianceFlagView:initView(data)
	self.allFlagData = data
	
	utils.dump(data,"AllianceCheckView:initView(data)")
	self.m_data =   AllianceFlagMgrInst:getTapData(self.curTag)
	for i = 1, 2 do
		local data = AllianceFlagMgrInst:getTapData(i)
		self:attachCallbackForData(data)
	end
	


	self:initSetFlag()

	self:registerTouchFuncs()


	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCancle, getLang("115021"))
	self.ui.m_btnTxt:setString(getLang("115061"))
	self.ui.m_desc1:setString(getLang("9900021"))

	AllianceFlagMgrInst:getChangeFlagEvent():add(self.onChangeResp,self)

	self:adaptForPad(
	{
		{node=self.ui.m_icon,offy=80},
		{node=self.ui.m_flagList,offy=200},
		{node=self.ui.m_btnNode,offy=70},

		{node=self.ui.m_buffNode,offy=285},
	}
	,nil,
    {
    }
    )

	self:refreshUI()
	
    return true
end

function AllianceFlagView:initSetFlag(  )
	
	local curFlag = AllianceFlagMgrInst:getCurrentFlag()
	
	if string.isNilOrEmpty(curFlag) then
		return
	end

	for i = 1, 2 do
		local data = AllianceFlagMgrInst:getTapData(i)
		for j, v in ipairs(data) do
			if string.find(curFlag,v.iconName) then
				self.curTag = i
				
				self.selectIndex[i] = j
				self.m_curCenterIdx = j
				break
			end
		end
	end
	

	
end


function AllianceFlagView:refreshUI()
	for i = 1, 2 do
		self.ui["m_btn"..i]:setEnabled(self.curTag ~= i)
	end
	self.m_data = AllianceFlagMgrInst:getTapData(self.curTag)
	self.ui:setTableViewDataSource("m_contentTable", self.m_data)



	 local curIdx = self.selectIndex[self.curTag]
	 if curIdx then
		self:replaceCenterFlag(curIdx)
		self:refreshChangeBtn(curIdx)
		self:setSelectd(curIdx)
		self:setToCell(curIdx)
		local info = self.m_data[curIdx]
		self:refreshFlagData(curIdx,info)
		self.m_curCenterIdx = curIdx
	else
		self.ui.m_buffNode:setVisible(false)
	end
	
end
--刷新点击旗帜 解锁条件 以及按钮更新
function AllianceFlagView:refreshFlagData(idx,info)
	

	-- 类型2捐献解锁 3巨龙排名解锁
	self.ui.m_lbText:setVisible(false)
	self.ui.m_nodeBtnTxt:setVisible(true)
	self.ui.m_nodeDonate:setVisible(false)
	if info.lockType == "2" or info.lockType == "3" then
		local curr_flag = AllianceFlagMgrInst:getCurrentFlag()
        local is_the_with_cur = not not string.find(curr_flag,info.iconName)
	   if tonumber(info.startTime) > 0 then
		  --已解锁
		  self.ui.m_btnChange:setEnabled(not is_the_with_cur)
	      self.ui.m_goldTxt:setString(info.changePrice or "")
       else
		   ---未解锁
			local text = info.lockType == "2" and "115801"   or "150299"
			self.ui.m_lbText:setVisible(true)
			self.ui.m_lbText:setString(getLang(text))
			self.ui.m_nodeBtnTxt:setVisible(false)
			self.ui.m_btnChange:setEnabled(info.lockType == "2")
		   if info.lockType == "2" then
			  --显示捐献条件
              
			  self:createDonateCondition(info)
			  
		   end
	   end
	end
	
	
end
--创建捐献条件
function AllianceFlagView:createDonateCondition(info)
	self.ui.m_nodeDonate:setVisible(true)
	local function createItem(index,pic,now,need)
		local picSp = CCLoadSprite:createSprite(pic)
		self.ui["m_nodeItem"..index]:removeAllChildren()
		CCCommonUtilsForLua:call("setSpriteMaxSize", picSp, 45, true)
		self.ui["m_nodeItem"..index]:addChild( picSp)
		self.ui["m_lbnow"..index]:setString(now.."/")
		
		self.ui["m_lbNeed"..index]:setString(need)
		self.ui["m_lbNeed"..index]:setPositionX( self.ui["m_lbnow"..index]:getPositionX()+self.ui["m_lbnow"..index]:getContentSize().width)
	end
	local index = 0
	if not table.isNilOrEmpty(info.resMax)  then
		for k, v in pairs(info.resMax) do
		    local pic = CCCommonUtilsForLua:call("getResourceIconByType", tonumber(k))
			local num = CCCommonUtilsForLua:call("getCurResourceByType", k) 
			num = info.res[k] or 0
			
			index = index +1
			createItem(index,pic,num,v) 
		end
	 end
	 if not table.isNilOrEmpty(info.itemMax) then
		for k, v in pairs(info.itemMax) do
			local pic = CCCommonUtilsForLua:call("getPropById", k, "icon")..".png"
			num = info.itemArr[k] or 0
			
			index = index +1
			createItem(index,pic,num,v)
		end
		
	 end
   for i = 1,4 do
	
	   self.ui["m_nodeDonate"..i]:setVisible(i <= index)

   end
end
function AllianceFlagView:onCellClick( idx,flagInfo )
	-- cclog("onCellClick %s",idx)
	self.super.onCellClick(self,idx,flagInfo)
	self.selectIndex[self.curTag] = self.m_curCenterIdx
    self:refreshFlagData(idx,flagInfo)


end
function AllianceFlagView:onChangeClick(pSender, event)
	local curIdx = self.selectIndex[self.curTag]
	local info = self.m_data[curIdx]
	if info and info.lockType == "2" and tonumber(info.startTime) == 0 then
	   --未解锁
	   ---弹出捐献界面
	   local data = {res = info.res,resMax = info.resMax,itemArr = info.itemArr,itemMax = info.itemMax,iconId = info.iconId }
	   local view =  Drequire("game.alliance.AllianceFlag.AllianceFlagDonateView"):create(data)
	   PopupViewController:addPopupView(view)

	   return
	end
    self.super.onChangeClick(self,pSender, event)
end

function AllianceFlagView:onEnter()
	registerScriptObserver(self, self.refreshUI, "AllianceFlagView_refresh")
end
function AllianceFlagView:onExit()
	unregisterScriptObserver(self, "AllianceFlagView_refresh")
end
return AllianceFlagView