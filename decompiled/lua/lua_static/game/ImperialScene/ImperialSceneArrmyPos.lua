

local ImperialSceneArrmyPos = class("ImperialSceneArrmyPos")


function ImperialSceneArrmyPos:ctor()
  
end 


local ArmyImageType = {
    -- 普通兵种
    ARM_IMAGE_BU = 1,
    ARM_IMAGE_RIDE = 2,
    ARM_IMAGE_GONG = 3,
    ARM_IMAGE_CHE = 4,
    
    -- 荣耀兵种
    ARM_IMAGE_GLORY6_BU = 5,            -- 5：荣耀步兵，目前只有圣骑士
    ARM_IMAGE_GLORY6_RIDE = 6,          -- 6：荣耀骑兵，目前只有狮鹫突袭者
    ARM_IMAGE_GLORY6_GONG = 7,          -- 7：荣耀弓兵，目前只有德尔掷油兵
    ARM_IMAGE_GLORY6_CHE_GRONDE = 8,    -- 8：荣耀车兵，格朗达重锤
    ARM_IMAGE_GLORY6_CHE_ELEPHANT = 9,  -- 9：荣耀车兵，战象 - 投石
    
    -- 14兵
    ARM_ANGEL_BU = 10,                   -- 10：天使步兵
    ARM_ANGEL_QI = 11,                   -- 11：天使骑兵
    ARM_ANGEL_GONG = 12,                 -- 12：天使弓兵
    ARM_ANGEL_CHE = 13,                  -- 13：天使车兵
    
    ARM_15_QIANG = 14,
    ARM_15_QI_SHE = 15,
    ARM_15_NU = 16,
    ARM_15_CHONG_CHE = 17,
    
    ARM_16_DUN = 18,
    ARM_16_QI = 19,
    ARM_16_GONG = 20,
    ARM_16_TOU_SHI = 21,
    
    ARM_17_DUN = 22,
    ARM_17_QIANG = 23,
    ARM_17_QI = 24,
    ARM_17_QI_SHE = 25,
    ARM_17_GONG = 26,
    ARM_17_NU = 27,
    ARM_17_TOU_SHE = 28,
    ARM_17_CHONG_CHE = 29,
    
    ARM_18_DUN = 30,
    ARM_18_QIANG = 31,
    ARM_18_QI = 32,
    ARM_18_QI_SHE = 33,
    ARM_18_GONG = 34,
    ARM_18_NU = 35,  -- 修正原注释中的编号错误（原为25）
    ARM_18_TOU_SHE = 36,
    ARM_18_CHONG_CHE = 37,
}


-- local armData = {
--     -- 基础武器/装备
--     [ARM_IMAGE_BU] = {rowWidth=20, colHeight=10, perX=10, perY=5, m_icon="a010", scale=1.6, tX=0, tY=0},
--     [ARM_IMAGE_RIDE] = {rowWidth=30, colHeight=15, perX=15, perY=7, m_icon="a020", scale=1.2, tX=0, tY=0},
--     [ARM_IMAGE_GONG] = {rowWidth=20, colHeight=10, perX=10, perY=5, m_icon="a060", scale=2, tX=0, tY=0},
--     [ARM_IMAGE_CHE] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="zhanche", scale=0.96, tX=0, tY=-20},
    
--     -- 荣耀6系列
--     [ARM_IMAGE_GLORY6_BU] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="Knight", scale=1.2, tX=0, tY=0},
--     [ARM_IMAGE_GLORY6_RIDE] = {rowWidth=30, colHeight=15, perX=30, perY=15, m_icon="GreffinF", scale=0.36, tX=0, tY=0},
--     [ARM_IMAGE_GLORY6_GONG] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="Zhidanbing", scale=2, tX=0, tY=0},
--     [ARM_IMAGE_GLORY6_CHE_GRONDE] = {rowWidth=30, colHeight=10, perX=30, perY=10, m_icon="Chongche", scale=0.6, tX=0, tY=-20},
--     [ARM_IMAGE_GLORY6_CHE_ELEPHANT] = {rowWidth=30, colHeight=10, perX=30, perY=10, m_icon="a100", scale=0.4, tX=0, tY=-20},
    
--     -- 天使系列
--     [ARM_ANGEL_BU] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="14bu", scale=0.6, tX=0, tY=0},
--     [ARM_ANGEL_QI] = {rowWidth=35, colHeight=20, perX=35, perY=20, m_icon="14qi", scale=0.7, tX=0, tY=-20},
--     [ARM_ANGEL_GONG] = {rowWidth=30, colHeight=15, perX=30, perY=15, m_icon="14gong", scale=0.7, tX=0, tY=0},
--     [ARM_ANGEL_CHE] = {rowWidth=30, colHeight=10, perX=30, perY=10, m_icon="14che", scale=0.9, tX=0, tY=-20},
    
--     -- 15系列
--     [ARM_15_QIANG] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="15qiang", scale=0.4, tX=0, tY=-30},
--     [ARM_15_QI_SHE] = {rowWidth=35, colHeight=20, perX=35, perY=20, m_icon="15qishe", scale=0.4, tX=0, tY=-20},
--     [ARM_15_NU] = {rowWidth=30, colHeight=15, perX=30, perY=15, m_icon="15nu", scale=0.4, tX=0, tY=-35},
--     [ARM_15_CHONG_CHE] = {rowWidth=30, colHeight=10, perX=30, perY=10, m_icon="15chongche", scale=0.6, tX=0, tY=-20},
    
--     -- 16系列
--     [ARM_16_DUN] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="16dun", scale=0.4, tX=10, tY=-20},
--     [ARM_16_QI] = {rowWidth=35, colHeight=20, perX=35, perY=20, m_icon="16qi", scale=0.4, tX=5, tY=-15},
--     [ARM_16_GONG] = {rowWidth=30, colHeight=15, perX=30, perY=15, m_icon="16gong", scale=0.4, tX=0, tY=-35},
--     [ARM_16_TOU_SHI] = {rowWidth=30, colHeight=10, perX=30, perY=10, m_icon="16toushi", scale=0.6, tX=20, tY=-50},
    
--     -- 17系列
--     [ARM_17_DUN] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="17dun", scale=0.4, tX=0, tY=-20},
--     [ARM_17_QIANG] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="17qiang", scale=0.4, tX=0, tY=-15},
--     [ARM_17_QI] = {rowWidth=35, colHeight=20, perX=35, perY=20, m_icon="17qi", scale=0.4, tX=0, tY=-15},
--     [ARM_17_QI_SHE] = {rowWidth=35, colHeight=20, perX=35, perY=20, m_icon="17qishe", scale=0.4, tX=25, tY=5},
--     [ARM_17_GONG] = {rowWidth=30, colHeight=15, perX=30, perY=15, m_icon="17gong", scale=0.4, tX=10, tY=-20},
--     [ARM_17_NU] = {rowWidth=30, colHeight=15, perX=30, perY=15, m_icon="17nu", scale=0.4, tX=10, tY=-30},
--     [ARM_17_TOU_SHE] = {rowWidth=30, colHeight=10, perX=30, perY=10, m_icon="17toushi", scale=0.6, tX=15, tY=-15},
--     [ARM_17_CHONG_CHE] = {rowWidth=30, colHeight=10, perX=30, perY=10, m_icon="17chongche", scale=0.6, tX=-15, tY=-35},
    
--     -- 18系列
--     [ARM_18_DUN] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="18dun", scale=0.4, tX=0, tY=-20},
--     [ARM_18_QIANG] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="18qiang", scale=0.4, tX=10, tY=-20},
--     [ARM_18_QI] = {rowWidth=35, colHeight=20, perX=35, perY=20, m_icon="18qi", scale=0.4, tX=5, tY=10},
--     [ARM_18_QI_SHE] = {rowWidth=35, colHeight=20, perX=35, perY=20, m_icon="18qishe", scale=0.4, tX=10, tY=-20},
--     [ARM_18_GONG] = {rowWidth=30, colHeight=15, perX=30, perY=15, m_icon="18gong", scale=0.4, tX=5, tY=-20},
--     [ARM_18_NU] = {rowWidth=30, colHeight=15, perX=30, perY=15, m_icon="18nu", scale=0.4, tX=0, tY=-35},
--     [ARM_18_TOU_SHE] = {rowWidth=30, colHeight=10, perX=30, perY=10, m_icon="18toushi", scale=0.6, tX=0, tY=20},
--     [ARM_18_CHONG_CHE] = {rowWidth=30, colHeight=10, perX=30, perY=10, m_icon="18chongche", scale=0.6, tX=0, tY=-25},
-- }

function ImperialSceneArrmyPos:initData(tbl)
	self.sType = tbl.stype
	  -- 提取最后两位(offsetX, offsetY)并生成1-37的键值对
	self.armData = {
    -- 基础武器/装备
    [ArmyImageType.ARM_IMAGE_BU] = {rowWidth=20, colHeight=10, perX= 20, perY=10, m_icon="a010", scale= 1, tX= 0, tY= 0},
    [ArmyImageType.ARM_IMAGE_RIDE] = {rowWidth=30, colHeight=15, perX=20, perY=10, m_icon="a020", scale=0.7, tX= 15, tY=15},
    [ArmyImageType.ARM_IMAGE_GONG] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="a060", scale= 1, tX= 0, tY= 0},
    [ArmyImageType.ARM_IMAGE_CHE] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="zhanche", scale=0.7, tX= 0, tY= 0},
    
    -- 荣耀6系列
    [ArmyImageType.ARM_IMAGE_GLORY6_BU] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="Knight", scale= 0.8, tX= -5, tY= -5},
    [ArmyImageType.ARM_IMAGE_GLORY6_RIDE] = {rowWidth=30, colHeight=15, perX=20, perY=10, m_icon="GreffinF", scale= 0.6, tX= 15, tY= 15},
    [ArmyImageType.ARM_IMAGE_GLORY6_GONG] = {rowWidth=20, colHeight=20, perX=20, perY=10, m_icon="Zhidanbing", scale= 0.8, tX= -10, tY= -10},
    [ArmyImageType.ARM_IMAGE_GLORY6_CHE_GRONDE] = {rowWidth=30, colHeight=10, perX=20, perY=10, m_icon="Chongche", scale= 0.35, tX= -25, tY=-25},
    [ArmyImageType.ARM_IMAGE_GLORY6_CHE_ELEPHANT] = {rowWidth=30, colHeight=10, perX=20, perY=10, m_icon="a100", scale=0.5, tX= -15, tY=-15},
    
    -- 天使系列
    [ArmyImageType.ARM_ANGEL_BU] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="14bu", scale= 0.8, tX= -15, tY= -15},
    [ArmyImageType.ARM_ANGEL_QI] = {rowWidth=35, colHeight=20, perX=20, perY= 10, m_icon="14qi", scale=0.4, tX=0, tY=-20},
    [ArmyImageType.ARM_ANGEL_GONG] = {rowWidth=30, colHeight=15, perX=20, perY=10, m_icon="14gong", scale=0.7, tX= 0, tY= 0},
    [ArmyImageType.ARM_ANGEL_CHE] = {rowWidth=30, colHeight=10, perX=20, perY=10, m_icon="14che", scale=0.6, tX= -10, tY= -45},
    
    -- 15系列
    [ArmyImageType.ARM_15_QIANG] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="15qiang", scale=0.5, tX= -10, tY= -20},
    [ArmyImageType.ARM_15_QI_SHE] = {rowWidth=35, colHeight=20, perX=20, perY=10, m_icon="15qishe", scale=0.4, tX= 0, tY= -15},
    [ArmyImageType.ARM_15_NU] = {rowWidth=30, colHeight=15, perX=20, perY=10, m_icon="15nu", scale=0.45, tX = 0, tY= -25},
    [ArmyImageType.ARM_15_CHONG_CHE] = {rowWidth=30, colHeight=10, perX=20, perY=10, m_icon="15chongche", scale=0.5, tX= 0, tY=-25},
    
    -- 16系列
    [ArmyImageType.ARM_16_DUN] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="16dun", scale=0.4, tX=0, tY= -25},
    [ArmyImageType.ARM_16_QI] = {rowWidth=30, colHeight=15, perX=20, perY= 10, m_icon="16qi", scale=0.4, tX= 0, tY= 0},
    [ArmyImageType.ARM_16_GONG] = {rowWidth=30, colHeight=10, perX=20, perY=10, m_icon="16gong", scale=0.4, tX= 0, tY=-25},
    [ArmyImageType.ARM_16_TOU_SHI] = {rowWidth=30, colHeight=15, perX=20, perY=10, m_icon="16toushi", scale=0.4, tX= 15, tY= -25},
    
    -- 17系列
    [ArmyImageType.ARM_17_DUN] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="17dun", scale=0.45, tX=  0, tY=- 35},
    [ArmyImageType.ARM_17_QIANG] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="17qiang", scale=0.4, tX=0, tY=-25},
    [ArmyImageType.ARM_17_QI] = {rowWidth=30, colHeight=15, perX=20, perY=10, m_icon="17qi", scale=0.4, tX=0, tY=-20},
    [ArmyImageType.ARM_17_QI_SHE] = {rowWidth=30, colHeight=15, perX=20, perY=10, m_icon="17qishe", scale=0.3, tX=0, tY= -5},
    [ArmyImageType.ARM_17_GONG] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="17gong", scale=0.4, tX=0, tY=-35},
    [ArmyImageType.ARM_17_NU] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="17nu", scale=0.4, tX= 0, tY=-45},
    [ArmyImageType.ARM_17_TOU_SHE] = {rowWidth=30, colHeight=15, perX=20, perY=10, m_icon="17toushi", scale=0.4, tX=0, tY=-25},
    [ArmyImageType.ARM_17_CHONG_CHE] = {rowWidth=30, colHeight=15, perX=20, perY=10, m_icon="17chongche", scale=0.4, tX=-15, tY=-25},
    
    -- 18系列
    [ArmyImageType.ARM_18_DUN] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="18dun", scale=0.45, tX= -15, tY=-35},
    [ArmyImageType.ARM_18_QIANG] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="18qiang", scale=0.4, tX=-15, tY=-25},
    [ArmyImageType.ARM_18_QI] = {rowWidth=30, colHeight=15, perX=20, perY=10, m_icon="18qi", scale=0.4, tX= 0, tY= -20},
    [ArmyImageType.ARM_18_QI_SHE] = {rowWidth=30, colHeight=15, perX=20, perY=10, m_icon="18qishe", scale=0.4, tX=0, tY=-25},
    [ArmyImageType.ARM_18_GONG] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="18gong", scale=0.4, tX=5, tY=-35},
    [ArmyImageType.ARM_18_NU] = {rowWidth=20, colHeight=10, perX=20, perY=10, m_icon="18nu", scale=0.4, tX=0, tY=-45},
    [ArmyImageType.ARM_18_TOU_SHE] = {rowWidth=30, colHeight=15, perX=20, perY=10, m_icon="18toushi", scale=0.4, tX=0, tY= -25},
    [ArmyImageType.ARM_18_CHONG_CHE] = {rowWidth=30, colHeight=15, perX=20, perY=10, m_icon="18chongche", scale=0.4, tX=-15, tY=-35},
}
end 
function ImperialSceneArrmyPos:create(tbl)

  local  m_ArrmyPos = ImperialSceneArrmyPos.new()
  m_ArrmyPos:initData(tbl)
  return m_ArrmyPos
end 

function ImperialSceneArrmyPos:getArmData()
	
	local data = self.armData[self.sType]


	return data
end 

return ImperialSceneArrmyPos