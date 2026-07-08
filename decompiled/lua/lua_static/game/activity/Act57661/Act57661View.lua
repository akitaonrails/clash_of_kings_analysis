--57661 活动图片入口
local Utils = Drequire('game.formationTrain.utils.Utils')
local Act57661View = class("Act57661View", function( )
	  return PopupBaseView:create()
end)
local Act57661Cell = class("Act57661View", cc.Node)

function  Act57661View:ctor()
   self.ctrl = require("game.activity.Act57661.Act57661Ctl").getInstance()
end

function Act57661View:create()
	local view = Act57661View.new()
	CCLoadSprite:call("loadDynamicResourceByName", "57661_face")
	utils.getExtendClass( "Template_ui" ):create(view,"Act57661View.ccbi",0,nil,true, {"onClickBtnJump"})
    if view:initNode() then return view end
end

function Act57661View:initNode( ) 
    self:createPicScrollView()
    return true
end
function Act57661View:createPicScrollView()
    local scrollView = cc.ScrollView:create()
	local viewSize = self.ui.m_nodeScroll:getContentSize()
	viewSize = CCSize(viewSize.width, viewSize.height)
	scrollView:setViewSize(viewSize)
	scrollView:setPosition(CCPoint(0,0))
	scrollView:setScale(1.0)
	scrollView:ignoreAnchorPointForPosition(true)
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
	scrollView:setBounceable(false)
	self.ui.m_nodeScroll:addChild(scrollView)
	self.ui.m_nodeUI:removeFromParent()
    scrollView:addChild(self.ui.m_nodeUI)
	self.ui.m_nodeUI:setAnchorPoint(0,0)
	local contentSize = self.ui.m_nodeUI:getContentSize()
    scrollView:setContentSize(contentSize)
	local a =  viewSize.height - contentSize.height
	scrollView:setContentOffset(cc.p(0, viewSize.height - contentSize.height))
    scrollView:setTouchEnabled(contentSize.height > viewSize.height)
    --添加活动图片内容
	self.actConfig = self.ctrl:getActConfig()
	if not table.isNilOrEmpty(self.actConfig) then
		for i,v in ipairs(self.actConfig) do
		    self:setCellUI(v,i)
		end
	end
end

function Act57661View:onClickBtnJump(pSender, event)
	local tag = pSender:getTag()
	if tag < 1 or tag > #self.actConfig then
		return
	end
	local config = self.actConfig[tag]
	if not config.startTimeN or not config.endTimeN then
		return
	end
	--活动没开始
	local now = getWorldTime()
	if now < config.startTimeN then
		--活动开始
		LuaController:flyHint("", "", getLang("52247058")) 
	elseif now >= config.endTimeN then
		--活动结束 
		LuaController:flyHint("", "", getLang("52247059")) 
	else
       self:jumpAct(config)
	end
end
 function Act57661View:jumpAct(config)
	local actId = config.actId
	local jump = config.jump
	--jump = "110,57555"
	if jump then
	   local temp = string.split(jump,",")
	   CCCommonUtilsForLua.jumpToTarget(temp[1],temp[2])
	else
	   ActivityController.getInstance():openActUI(actId)
	end
 end
 function Act57661View:setCellUI(v,index)
	local lbTime = self.ui["m_lbTime"..index]
	--活动时间读前端配置
	local isTimeRight = v.startTime and  v.endTime and v.startTime~= "" and v.endTime ~= ""
	if  not isTimeRight then
		lbTime:setString(getLang("default"))
		return
	end
	--获得格林尼治时间秒
	local function getTime(strDate)
		--时间格式 2022-01-17-00-00
		-- os.time(table)得到格林尼治时间为1970.01.01-00：00：00时本时区的时间(北京为8点)到本时区table时刻，经过的秒数
	    local date = string.split(strDate,"-")
		local time = os.time({ year = tonumber(date[1]),  month =  tonumber(date[2]),  day = tonumber(date[3]), 
		hour =  tonumber(date[4] or 0), min =  tonumber(date[5] or 0), sec =  tonumber(date[6] or 0) })
		local zone = os.difftime(os.time(), os.time(os.date("!*t", os.time())))--时差
		return time + zone
	end
	v.startTimeN = getTime(v.startTime) 
	v.endTimeN = getTime(v.endTime)
	 --活动时间
	local now = getWorldTime()
    local startTime = os.date("!%m.%d",v.startTimeN)
	local endTime =  os.date("!%m.%d",v.endTimeN - 5)--策划要求显示
	local isStart = now >= v.startTimeN and now < v.endTimeN
	local time = isStart and getLang("52247057") or startTime.."~"..endTime
	local color = isStart and ccc3(0,255,0) or self.ui["m_lbTime"..index]:getColor()
	lbTime:setString(time)
	lbTime:setColor(color)
    --活动名称
	self.ui["m_lbName"..index]:setString(getLang(v.name))
	if v.action then
		self:playAction(v.action,self.ui["m_spr"..index])
	end
end
--direction 1左右 2上下
function Act57661View:playAction(direction,node)
	local direction = tonumber(direction)
	local xy = 0
	local x,y = node:getPosition()
	
	
	local action = cc.ActionFloat:create(20,0,360,function(v)
		v = v/math.pi
		local temp = {x,y}
	    temp[direction] = temp[direction] + math.sin(v)*2
		
		node:setPosition(ccp(unpack(temp)))
	end)
	local repeatA = cc.RepeatForever:create(action)
	node:stopAllActions()
	node:runAction(repeatA)
end
function Act57661View:onEnter( )
	local name = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",   self.ctrl.actId, "name")  
	self:setTitleName(getLang(name))
end
function Act57661View:onExit( )
end
return Act57661View