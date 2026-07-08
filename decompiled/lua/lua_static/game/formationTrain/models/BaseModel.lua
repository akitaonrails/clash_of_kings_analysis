-- @Author: yanwei
-- @Date:   2020-01-09 14:09:42
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-01-17 16:24:26
-- 现在control类有些臃肿，当数据量比较大时，建立model类
-- 数据类的基类，一些数据的操作可以在当前类中完成，分摊control类的部分功能
local BaseModel = class('BaseModel')

function BaseModel:ctor( name, ... )
	self.modelName = name
	self._data = {}
	self:init(...)
end

function BaseModel:init(  )
	
end

--格式化数据 网络数据
function BaseModel:parse( tbl )
	if type(tbl) == "boolean" then
		return
	end
	self._data = tbl
end

function BaseModel:setData( data )
	self._data = data
end

function BaseModel:getData(  )
	return self._data
end

function BaseModel:getValue( key, defaultValue )
	local value = self._data[key]
	return value or defaultValue
end

function BaseModel:setValue( key, value )
	self._data[key] = value
end

return BaseModel