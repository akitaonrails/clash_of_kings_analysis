--主题导航 倒计时界面

local ThemeGuideCountDown = class("ThemeGuideCountDown", function( )
	  return PopupBaseView:create()
end)

function  ThemeGuideCountDown:ctor()
end

function ThemeGuideCountDown:create(config)
	local view = ThemeGuideCountDown.new()
	utils.getExtendClass( "Template_ui" ):create(view,"ThemeGuideCountDown.ccbi",0,nil,true,{"onClickBtnClose"})
	if view:initNode(config) then return view end
end


function ThemeGuideCountDown:initNode( config) 
	-- self.ui.m_lb1:setString(getLang(52246997))
	
	-- self.ui.m_lb3:setString(getLang(52246997))
	self.ui.m_lbTimeTitle:setString(getLang(52098320))
	local names = string.split(config.name, "|")
	self.ui.m_lbFrontTitle:setString(getLang(names[1]))
	if #names > 1 then
		self.ui.m_lbSubhead:setString(getLang(names[2]))
	end
	
	self.ui.m_lbDesc:setString(getLang(config.desc))
	self.ui.m_lbDesc1:setString(getLang(config.desc))
    --倒计时
	self.endtime = tonumber(config.endTime)
	if self.endtime > getTimeStamp() then
		local num_png_map ={}
		local spr_arr = {}
		for i=1,10 do
			local key = tostring(i-1)
			num_png_map[key] = "zhuxian_huodongdaojishi_"..key..".png"
		end
		for i=1,8 do
			table.insert(spr_arr,self.ui["m_num"..i])
		end
		self.sprLabel = Drequire("utils.spriteLabel").create("",num_png_map,spr_arr)
		self:addChild(self.sprLabel)
		self.entry = scheduleLuaScriptFunc(self, self.onUpdateTime)
		self:onUpdateTime(0)
	end
    return true
end
function ThemeGuideCountDown:onUpdateTime(dt)
    local leftTime = self.endtime - getTimeStamp()
	if leftTime > 0 then
		self.sprLabel:setString(self:getTime(leftTime))
	else
		if self.entry then
			unscheduleLuaScriptFunc(self.entry)
			self.entry = nil
		end
		self.sprLabel:setString(self:getTime(0))
	end
end
function ThemeGuideCountDown:getTime(t)
	local day = math.floor(t / 24/3600)
	local hour = math.floor((t - day*24*3600)/3600)
    local min  = math.floor ((t - day*24*3600-hour*3600)/60)
    local sec  = t - day*24*3600-hour*3600-min*60
	return string.format("%02d%02d%02d%02d", day, hour, min, sec)
end
function ThemeGuideCountDown:onClickBtnClose()
	PopupViewController:call("removePopupView", self)
end
function ThemeGuideCountDown:onEnter( )
end
function ThemeGuideCountDown:onExit( )
	if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end
return ThemeGuideCountDown