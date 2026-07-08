local PlayerSearchInfo = class("PlayerSearchInfo")
PlayerSearchInfo.__index = PlayerSearchInfo

function PlayerSearchInfo:ctor()
	self.lang = ""
	self.name = ""
	self.pic = ""
	self.power = 0
	self.uid = ""
	self.alliancename = ""
	self.level = 0
	self.serverId = -1
	self.abbr = ""
end

function PlayerSearchInfo:ctor(dict)
	if(dict.lang) then
		self.lang = dict.lang
	else
		self.lang = ""
	end
	if(dict.name) then
		self.name = dict.name
	else
		self.name = ""
	end
	if(dict.pic) then
		self.pic = dict.pic
	else
		self.pic = ""
	end
	if(dict.power) then
		self.power = dict.power
	else
		self.power = 0
	end
	if(dict.uid) then
		self.uid = dict.uid
	else
		self.uid = ""
	end
	if(dict.alliancename) then
		self.alliancename = dict.alliancename
	else
		self.alliancename = ""
	end
	if(dict.level) then
		self.level = dict.level
	else
		self.level = 0
	end
	if(dict.serverId) then
		self.serverId = dict.serverId
	else
		self.serverId = -1
	end
	if(dict.abbr) then
		self.abbr = dict.abbr
	else
		self.abbr = ""
	end
	-- body
end

return PlayerSearchInfo