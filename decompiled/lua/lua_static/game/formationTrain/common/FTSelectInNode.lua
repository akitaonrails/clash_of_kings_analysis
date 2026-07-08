-- @Author: yanwei
-- @Date: 2021-08-17 14:32:26
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-08-17 14:34:21
-- 阵法锦盒阵法图标
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTIconBase = Drequire('game.formationTrain.new.FTIconBase')
local FTSelectInNode = class('FTSelectInNode', cc.Node, FTIconBase)

function FTSelectInNode:create(  )
	local node = FTSelectInNode.new()
	CCBLoadFile('FTListItemBase', node)
	node:initView()
	return node
end

function FTSelectInNode:initView(  )
    self.control = FormationTrainCtr:getInstance()
    self.bagModel = self.control:getBagModel()
    self.configModel = self.control:getConfigModel()
end

function FTSelectInNode:refreshByBasicId(basicId)
	--刷新数据
    local ftobj = {
        basicId = basicId,
        baseConfig = self.configModel:getFTBasicConfigById(basicId)
    }
	self.data = ftobj
	self:setNormalPros({
		icon = self.m_icon, 
		bg = self.m_kuang_bg, 
		-- name_pos = self.m_name, 
	}, self.data)
	-- local baseConfig = data.baseConfig
	-- local quality = baseConfig.quality -- 品质
	-- self:setNameColor(self.m_name, quality)
end

function FTSelectInNode:setItemSize(size)
    self:setScale(size/96)
end


function FTSelectInNode:onClickSelf(  )
	
end


function FTSelectInNode:onEnter(  )
end

function FTSelectInNode:onExit(  )
end
return FTSelectInNode