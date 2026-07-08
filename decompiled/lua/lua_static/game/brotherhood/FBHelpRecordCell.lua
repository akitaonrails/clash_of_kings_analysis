FBHelpRecordCell = class("FBHelpRecordCell",
	function()
		return cc.Layer:create()
	end
)
FBHelpRecordCell.__index = FBHelpRecordCell

function FBHelpRecordCell:create(info)
	local view = FBHelpRecordCell.new()
	if (view:initView(info)) then
		return view
	end
end

function FBHelpRecordCell:initView(info)
	local proxy = cc.CCBProxy:create()
	local ccbUri = "FBHelpRecordCell_v2.ccbi"
	local node = CCBReaderLoad(ccbUri, proxy, self)
	local size = node:getContentSize()
	self:addChild(node)
	self:setContentSize(size)
	self:setData(info)

	return true
end

function FBHelpRecordCell:setData(info)
	self.m_info = info
	
	local name = self.m_info:valueForKey("name"):getCString()
	self.m_descTxt:setString(getLang("107064", name))

	local helpTime = self.m_info:valueForKey("time"):doubleValue()
	local worldTime = GlobalData:call("shared"):call("getWorldTime")
	local changeTime = GlobalData:call("shared"):call("changeTime", helpTime / 1000)
	local dt = worldTime - changeTime
	local timestr = ""
	local timedt = 0
	if (dt >= 24 * 60 * 60) then
		timedt = math.floor(dt / (24 * 60 * 60))
		timestr = tostring(timedt)
		timestr = timestr .. getLang("105592")
	elseif (dt >= 60 * 60) then
		timedt = math.floor(dt / (60 * 60))
		timestr = tostring(timedt)
		timestr = timestr .. getLang("105591")
	elseif (dt >= 60) then
		timedt = math.floor(dt / 60)
		timestr = tostring(timedt)
		timestr = timestr .. getLang("105590")
	else
		timestr = "1"
		timestr = timestr .. getLang("105590")
	end

	timestr = timestr .. " "
	timestr = timestr .. getLang("105593")
	self.m_timeTxt:setString(timestr)
end