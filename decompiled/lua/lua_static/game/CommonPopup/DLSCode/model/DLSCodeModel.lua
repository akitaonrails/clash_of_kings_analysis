-- @Author: yuanjinjuan
-- @Date: 2024-09-24 14:41:37
-- @Last Modified by:   yuanjinjuan
-- @Last Modified time: 2024-09-24 14:41:37
-- 龙语秘典列表
local BaseModel = Drequire('game.formationTrain.models.BaseModel')
local DLSCodeModel = class('DLSCodeModel', BaseModel)

function DLSCodeModel:init(  )
	self.control = NCPetController:getInstance()
	self.m_loadData = false
	self.m_effects = {} --作用号的映射表
end

function DLSCodeModel:parse( tbl )
	self.super.parse(self, tbl)
	self._data.bookArr = self._data.bookArr or {}
	self._data.maxNum =  self._data.maxNum
	--self:initBaseConfig()
	--self:initPetEffects()
	--self:initPetPower()
	CCLoadSprite:call("loadDynamicResourceByName", "NightPetIcon_face")
	self.m_loadData = true
	--self:bindHeroPet()
end

function DLSCodeModel:initBaseConfig()
	-- 初始化基础信息
	local petList = self:getBookData()
	local newList = {}
	for k, v in ipairs(petList) do
		self:setBaseConfig(v)
		newList[v.baseId] = v
	end
	self._data.bookArr = newList
end

function DLSCodeModel:isLoadDone( ... )
	-- 是否加载完数据
	return self.m_loadData
end

function DLSCodeModel:getBookData()
	-- 新龙语信息
	return self._data.bookArr or {}
end

function DLSCodeModel:getOneBookPageInfo(uuid)
	local arrPage = {}
	if self._data.allWordsArr ~= nil then
		for k, v in ipairs(self._data.allWordsArr) do
			if v.uuid == uuid then
				arrPage = v.pageArr
				break
			end
		end
	end
	return arrPage
end

function DLSCodeModel:addBook(data)
	table.insert(self._data.bookArr,data)
end

function DLSCodeModel:getBookByUuid(uuid)
	for key, v in pairs(self._data.bookArr) do
		if v.uuid == uuid then
			return v
		end
	end
	return nil
end

function DLSCodeModel:upBook(data)
	for key, v in pairs(self._data.bookArr) do
		if v.uuid == data.uuid then
			self._data.bookArr[key] = data
		end
	end
end

function DLSCodeModel:getBookMaxNum()
	return self._data.maxNum
end

function DLSCodeModel:getPetObjById(baseId)
	
	local petData = self:getBookData()
	return petData[baseId]
end



return DLSCodeModel