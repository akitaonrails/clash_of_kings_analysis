-- @Author: yanwei
-- @Date:   2020-09-18 11:20:53
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-09-29 10:15:37
-- 协议请求
local ConstData = Drequire('game.swordOfKnight.models.SwordOfKnightConstData')
local SwordOfKnightController = require('game.swordOfKnight.SwordOfKnightController')
local SOKCmd = class('SOKCmd')
function SOKCmd:create(  )
	local cmdManager = SOKCmd.new()
	cmdManager:init()
	return cmdManager
end
function SOKCmd:init(  )
end
------------------------协议开始--------------------
local SOKCommandBase = class('CommandBase', LuaCommandBase)
function SOKCommandBase:send(  )
	LuaCommandBase.send(self)
	-- test yanwei
	local tbl = dictToLuaTable(self.data)
	dump(tbl, 'handleRequest--'..self.name)

	-- test yanwei
	-- Dprint('receiveCMD--', self.name)
	--[[
	if self.name == 'swordInStone.wearList' then
		tbl = {
			infos = {
				{
					pos  = '1',
					level = '0',
					purifyCount = '0',
					active = '0',
					exp = '100',
				},
				{
					pos  = '2',
					level = '1',
					purifyCount = '0',
					active = '0',
					exp = '100',
				},
				{
					pos  = '3',
					level = '1',
					purifyCount = '0',
					active = '0',
					exp = '100',
				},
				{
					pos  = '4',
					level = '1',
					purifyCount = '0',
					active = '0',
					exp = '100',
				},
				{
					pos  = '5',
					level = '1',
					purifyCount = '0',
					active = '0',
					exp = '100',
				},
				{
					pos  = '6',
					level = '1',
					purifyCount = '0',
					active = '0'
				},
				{
					pos  = '7',
					level = '1',
					purifyCount = '0',
					active = '0',
					exp = '100',
				},
				{
					pos  = '8',
					level = '1',
					purifyCount = '0',
					active = '0',
					exp = '100',
				}
			}
		}
		self:dealData(tbl)
	elseif self.name == 'swordInStone.levelUp' then
		tbl = {
			level = '0',
			purifyCount = '0',
			exp = '200',
			crit= '1',
			itemArray = {}
		}
		self:dealData(tbl)
	elseif self.name == 'swordInStone.active' then
		tbl = {
			active = '1'
		}
		self:dealData(tbl)
	end
	]]

end
function SOKCommandBase:handleReceive( dict )
	local tbl = self:parseMsg(dict)
	
    if type(tbl) == "boolean" then
        return tbl
    end
    --test yanwei
    dump(tbl, 'handleReceive--'..self.name)
    self:dealData(tbl)
	return true
end
function SOKCommandBase:dealData( tbl )
	-- donothing
end

local SOKTestCmd = class('SOKTestCmd', SOKCommandBase)
function SOKTestCmd.create(  )
	local cmd = SOKTestCmd.new()
	cmd:initWithName("test.main")
	cmd:putParam('flush', CCInteger:create(1))
	cmd:putParam('position', CCString:create('1'))
	cmd:send() 
end

function SOKTestCmd:dealData( tbl )

end

--[[
stoneObj = {
	pos 位置
	level 等级
	purifyCount 当前等级净化次数
	active 是否激活
}
--]]

-- swordInStone.wearList 石中剑穿戴列表
-- 	参数：无
-- 	返回
-- 	infos: Array
-- 	[
-- 		stoneObj
-- 	]
local SWearListCmd = class('SWearListCmd', SOKCommandBase)
function SWearListCmd.create(  )
	local cmd = SWearListCmd.new()
	cmd:initWithName('swordInStone.wearList')
	cmd:send()
end

function SWearListCmd:dealData(tbl)
	local control = SwordOfKnightController.getInstance()
	control:getSOKModel():parseWearListS(tbl)
	gNotifierCenter:trigger(ConstData.NOTIFI.SOKWearListS, tbl)
end

-- swordInStone.levelUp 石中剑升级
	-- 参数 
	-- pos(int)
	-- 返回
	-- level|int|等级
	-- purifyCount|int|当前等级净化次数
	-- crit(bool) 是否是暴击
	-- itemArray|array|需要更新的道具列表
local SLevelUpCmd = class('SLevelUpCmd', SOKCommandBase)
function SLevelUpCmd.create( pos )
	local cmd = SLevelUpCmd.new()
	cmd.sPos = pos
	cmd:initWithName('swordInStone.levelUp')
	cmd:putParam('pos', CCInteger:create(pos))
	cmd:send()
end

function SLevelUpCmd:dealData( tbl )
	tbl.pos = self.sPos
	local control = SwordOfKnightController.getInstance()
	control:getSOKModel():dealLevelUpS(tbl)
	gNotifierCenter:trigger(ConstData.NOTIFI.SOKLevelUpS, tbl)
end

-- swordInStone.active 激活/取消激活
	-- 参数
	-- pos(int)
	-- 返回
	-- active
local SActiveCmd = class('SActiveCmd', SOKCommandBase)
function SActiveCmd.create( pos )
	local cmd = SActiveCmd.new()
	cmd.sPos = pos
	cmd:initWithName('swordInStone.active')
	cmd:putParam('pos', CCInteger:create(pos))
	cmd:send()
end

function SActiveCmd:dealData( tbl )
	tbl.pos = self.sPos
	local control = SwordOfKnightController.getInstance()
	control:getSOKModel():dealActiveS(tbl)
	gNotifierCenter:trigger(ConstData.NOTIFI.SOKActiveS, tbl)
end

-- swordInStone.wear 英雄佩戴剑心
-- 	参数	
-- 	newGeneralId|int|英雄id
-- 	pos|int|剑心位置
-- 	返回
-- 	无
local SWearCmd = class('SWearCmd', SOKCommandBase)
function SWearCmd.create( id, pos )
	pos = tonumber(pos)
	id = tonumber(id)
	local cmd = SWearCmd.new()
	cmd.sPos = pos
	cmd.heroId = id
	cmd:initWithName('swordInStone.wear')
	cmd:putParam('pos', CCInteger:create(pos))
	cmd:putParam('id', CCInteger:create(id))
	cmd:send()
end
function SWearCmd:dealData( tbl )
	-- 暂不处理
end



------------------------协议结束--------------------

function SOKCmd:reqSWearList(  )
	SWearListCmd.create()
end

function SOKCmd:reqSLevelUp( pos )
	SLevelUpCmd.create(pos)
end

function SOKCmd:reqSActive( pos )
	SActiveCmd.create(pos)
end

function SOKCmd:reqWear( id, pos )
	SWearCmd.create(id, pos)
end

return SOKCmd

