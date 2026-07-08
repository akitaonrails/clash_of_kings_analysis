local SBFCController = require("game.SkyBattlefield.SBFCamp.controler.SBFCController").getInstance()
local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController")
local ccud = cc.UserDefault:getInstance()
local SBFSwitchMessageView = class("SBFSwitchMessageView", function()
        return PopupBaseView:create()
    end
)

local SBFSwitchMessageCell = class("SBFSwitchMessageCell",cc.Layer)

function SBFSwitchMessageView:create()
	local view = SBFSwitchMessageView.new()
	 Drequire("game.SkyBattlefield.SBFCamp.ui.SBFSwitchMessageView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function SBFSwitchMessageView:initView()
	
    CCCommonUtilsForLua:call("setButtonTitle", self.m_useBtn, getLang("52802823"))
	self.ui.m_pLabelTittle:setString(getLang("190015"))
   
	self.m_data = {}
	registerTouchHandler(self)
	self:initTableView()
    return true
end


function SBFSwitchMessageView:onButtonClose()
    self:call("closeSelf")	
end 

function SBFSwitchMessageView:updateView(logArr)
     
	self.m_data = {}

	 local rootKey = "skyChangeCamp_"..PlayerInfoController:getUid()

	if SBFCController:isbattlefieldLeader() then 
        for _,v in pairs(SBFCController.campChangeData.campApplyList) do
			
		   if tonumber(v.state) ~= 3 then --这里只需要还没判断的
			    local data = {}
				data.mainType  = 1
				data.isAgree = true
				data.config = v
				data.sortOrder =  tonumber(v.state) == 0 and 1 or 0
				data.sortOrder1 =  tonumber(v.state) == 0 and tonumber(v.createTime) or tonumber(v.replyTime)
				table.insert(self.m_data, data)
		   end 
          
        end
	else   
		 local isView = true
         for _,v in pairs(SBFCController.campChangeData.userApplyList or {}) do
			if tonumber(v.state) == 3 then --如果已经加入了一个阵营,这里就不展示了
				isView = false
				break
			end
        end
        if isView then
			for _,v in pairs(SBFCController.campChangeData.userApplyList or {}) do
				if tonumber(v.state) ~= 3 then --这里只需要同意进入的
					local data = {}
					data.mainType  = 1
					data.isAgree = false
					data.config = v
					data.sortOrder = 0
					data.sortOrder1 = tonumber(v.createTime)
					table.insert(self.m_data, data)

					 local key = rootKey.."_"..v.uuid.."_"..v.state.."_"..v.uid
					 ccud:setBoolForKey(key, false)
				end
			end 
		end
	end 
    
	for _,v in pairs(logArr) do --这里是消息
		local data = {}
		data.mainType  = 2
		data.config = v
		data.isAgree = false

		data.sortOrder = 0
		data.sortOrder1 = tonumber(v.createTime)

		table.insert(self.m_data,data)
		local key = rootKey.."_"..v.uid.."_"..v.createTime
		ccud:setBoolForKey(key, false) --这里要判断下是否存在
	end 
    ccud:flush()


	table.sort(self.m_data, function(a,b)  
		  
		   if a.sortOrder == b.sortOrder then
				return a.sortOrder1 > b.sortOrder1
		   else
				return a.sortOrder > b.sortOrder
		   end
	 end)
	self.m_tableView:reloadData()
	
end 
function SBFSwitchMessageView:onEnter()
	  
	gNotifierCenter:listen("switchCampView_campChangeLog",self.updateView, self)

	self:requestData()
end

function SBFSwitchMessageView:onExit()
   gNotifierCenter:ignore("switchCampView_campChangeLog",self.updateView, self)
end
function SBFSwitchMessageView:requestData()

 	local callBack = function()
		SBFCController:reqCampChangeLog()
		
	end
	SBFCController:reqCampChangeData(callBack)

end 


function SBFSwitchMessageView:campChangeReply(uuid,state)
      
	local fun = function() 
			self:requestData()
	end
	 SBFCController:reqCampChangeReply(uuid,state,fun)
end

function SBFSwitchMessageView:initTableView()
    self.ui.m_listNode:removeAllChildren()
	--self.m_listNode:setContentSize(cc.size(self.m_listNode:getContentSize().width,self.m_listNode:getPositionY()-100))
    self.viewSize = self.ui.m_listNode:getContentSize()
    self.m_tableView = cc.TableView:create(self.viewSize)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_listNode:addChild(self.m_tableView)
end

function SBFSwitchMessageView:cellSizeForTable(table, idx)
	return 580, 150
end

function SBFSwitchMessageView:tableCellAtIndex(table, idx)

	if idx >= #self.m_data then return end

    local luaIndex  = idx +1 
	local itemData =  self.m_data[luaIndex]
	local cell = table:dequeueCell()
	if not cell then 

		local callback = function(uuid,isAgree)
             
			local state = isAgree and 1 or 2
			self:campChangeReply(uuid,state)
		   
		end
		
		cell = SBFSwitchMessageCell:create(callback) --默认为0
	end
	cell:refreshCell(itemData)
	return cell
end

function SBFSwitchMessageView:numberOfCellsInTableView(table)
	return #self.m_data
end



function SBFSwitchMessageView:onTouchBegan(x, y)
	return true
end

function SBFSwitchMessageView:onTouchMoved(x, y)
end

function SBFSwitchMessageView:onTouchEnded(x, y)
	if touchInside(self.ui.m_touchNode, x, y) == false then
        self:call("closeSelf")						
	end
end

local ButtonSmoker = Drequire("Editor.ButtonSmoker")
---------------------------SBFSwitchMessageCell------------------------------
function SBFSwitchMessageCell:create(callback)
    local view = SBFSwitchMessageCell:new()
    utils.getExtendClass("Template_ui"):create(view, "SBFSwitchMessageCell.ccbi", 0, nil, true, {"onButtonAgree","onButtonDenial"})
    if view:initView(callback) then
        return view
    end

    return nil
end


function SBFSwitchMessageCell:initView(callback)
    
	ButtonSmoker:setText(self.ui.m_pButtonAgree, "103774")
	ButtonSmoker:setText(self.ui.m_pButtonDenial, "103742")

	self.callback = callback
    return true
end

function SBFSwitchMessageCell:onButtonAgree()
    local function callfunc()
		if self.callback then
			self.callback(self.config.uid,true)
		end
    end  
	YesNoDialog:call("showYesNoFun",getLang("360464"),cc.CallFunc:create(callfunc),getLang("110031"), nil, getLang("cancel_btn_label"))
end
function SBFSwitchMessageCell:onButtonDenial()
    local function callfunc()
       if self.callback then
			self.callback(self.config.uid,false)
		end
    end  
	YesNoDialog:call("showYesNoFun",getLang("360465"),cc.CallFunc:create(callfunc),getLang("110031"), nil, getLang("cancel_btn_label"))
end

function SBFSwitchMessageCell:setHead()
     
	self.ui.m_pNodeHead:removeAllChildren()
    
	local data = self.config.userInfo

	local head     = data.pic or "g044"
	head           = head .. ".png"
	local uid      = data.uid
	local picVer   = data.picVer
	local picfraId = data.picfraId
	local picSpr   = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, head, picfraId, picVer, 80)

	self.ui.m_pNodeHead:addChild(picSpr)
end 


function SBFSwitchMessageCell:onEnter()

end

function SBFSwitchMessageCell:onExit()
	
end
-- function SBFSwitchMessageCell:refreshCell(data)
-- end
function SBFSwitchMessageCell:refreshCell(data)
	self.m_data = data
    
	self.config = self.m_data.config

	self.ui.m_pNodeRequest:setVisible(self.m_data.isAgree ) --是否展示申请面板
	self.ui.m_pLabelMessage:setVisible(not self.m_data.isAgree)
    
	self.ui.m_pNodeState0:setVisible(false)
	self.ui.m_pSpriteState1:setVisible(false)
	self.ui.m_pSpriteState2:setVisible(false)
	if self.m_data.mainType == 1 then --申请加入

		if self.m_data.isAgree then 

			self:setHead()
			local time = tonumber(self.config.createTime)
			self.ui.m_pLabelTime:setString(utils.foramtInstantTime(tonumber(time / 1000)))
			self.ui.m_pLabelName:setString(self.config.userInfo.name)
			self.ui.m_pLabelPower:setString(CC_CMDITOA(tonumber(self.config.userInfo.power)))
            
			if   self.config.state == "0" then
				self.ui.m_pNodeState0:setVisible(true)
			elseif self.config.state == "1" then
				self.ui.m_pSpriteState1:setVisible(true)
			elseif self.config.state == "2" then
				self.ui.m_pSpriteState2:setVisible(true)
			end 
		else 

			local time = tonumber(self.config.state) == 0 and self.config.createTime or self.config.replyTime
           
			self.ui.m_pLabelTime:setString(utils.foramtInstantTime(tonumber(time / 1000)))
           
			if   self.config.state == "0" then
				self.ui.m_pLabelMessage:setString(getLang("360417",tonumber(self.config.campId) +1 ))
			elseif self.config.state == "1" then
				self.ui.m_pLabelMessage:setString(getLang("360419"))
			elseif self.config.state == "2" then
				self.ui.m_pLabelMessage:setString(getLang("360418"))
			elseif self.config.state == "3" then
			
			end 
		
		    
		 end 
	else 
		self.ui.m_pLabelTime:setString(utils.foramtInstantTime(tonumber(self.config.createTime / 1000)))
		 local str = getLang("360420",self.config.userInfo.name,tonumber(self.config.campId) +1 )
		self.ui.m_pLabelMessage:setString(str)
	end
end

return SBFSwitchMessageView