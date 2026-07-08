

local SkyInnerCityCtrl = class("SkyInnerCityCtrl")

SkyInnerCityCtrlIns =  SkyInnerCityCtrlIns or nil
function SkyInnerCityCtrl.getInstance()
	if  SkyInnerCityCtrlIns == nil then
        SkyInnerCityCtrlIns = SkyInnerCityCtrl.new()
	end
	return SkyInnerCityCtrlIns
end

function SkyInnerCityCtrl:ctor()
    self.tileTbl = {}
end

function SkyInnerCityCtrl:createInnerLayer()
    return cc.Layer:create()
end

function SkyInnerCityCtrl:test()
    dump(self:GetGridByIndexWithMapSize(43, 8, 8))
    return self:GetIndexByGridWithMapSize( 7, 6, 8, 8)
end



--[[********************************************************************************************
 *                        以下是内城坐标系转换接口，坐标系设计如下                                    *
 
50	51	52	53	54	55	56	57       1,8  2,8  3,8  4,8  5,8  6,8  7,8  8,8
49	26	27	28	29	30	31	58       1,7  2,7  3,7  4,7  5,7  6,7  7,7  8,7
48	25	10	11	12	13	32	59       1,6  2,6  3,6  4,6  5,6  6,6  7,6  8,6
47	24	9	2	3	14	33	60       1,5  2,5  3,5  4,5  5,5  6,5  7,5  8,5
46	23	8	1	4	15	34	61       1,4  2,4  3,4  4,4  5,4  6,4  7,4  8,4
45	22	7	6	5	16	35	62       1,3  2,3  3,3  4,3  5,3  6,3  7,3  8,3
44	21	20	19	18	17	36	63       1,2  2,2  3,3  4,2  5,2  6,2  7,2  8,2
43	42	41	40	39	38	37	64       1,1  2,1  3,1  4,1  5,1  6,1  7,1  8,1

   上面是index坐标系统，从图的          上图与左图对应，标注了每个index所对应的 x,y 位置
   中心点为原点，方向为 上右下左，        下面的接口 是可以将 x,y 与 index 互转的方法
   螺旋型扩展                          具体互转算法看具体实现
 *                                                                                             *
 *=============================================================================================]]


--[[********************************************************************************************
 * GetGridByIndexWithMapSize -- 通过 index 获得 x,y                                             *
 *                              将返回一个 Point 类型数据                                         *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       index     : 螺旋型 index                                                               *
 *       mapWidth  : 地图宽度                                                                   *
 *       mapHeight : 地图高度                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function SkyInnerCityCtrl:GetGridByIndexWithMapSize(index, mapWidth, mapHeight)
    --地图中心点 x y 
    local centerX = math.ceil(mapWidth / 2)
    local centerY = math.ceil(mapHeight / 2)
    return self:GetGridByIndexWithCenter(index, centerX, centerY)
end

--[[********************************************************************************************
 * GetGridByIndexWithCenter -- 通过 index 获得 x,y                                              *
 *                              将返回一个 Point 类型数据                                         *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       index   : 螺旋型 index                                                                 *
 *       centerX : 地图中心点x                                                                   *
 *       centerY : 地图中心点y                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function SkyInnerCityCtrl:GetGridByIndexWithCenter(index, centerX, centerY)
    if index == 1 then 
        return cc.p(centerX, centerY)
    end

    local o = math.sqrt(index)
    local flooro = math.floor(o)

    -- dump(o, "开方结果")
    -- dump(flooro, "向下取整结果")
    local side = 0
    if flooro < o then 
        --非整数
        if flooro%2 == 0 then 
            side = flooro + 1
        else
            side = flooro + 2
        end
    else
        --整数
        if o%2 == 0 then 
            side = o + 1
        else
            side = o
        end
    end

    -- local perimeter = side * 2 + (side-2)*2
    -- local maxId = side * side
    -- local minId = maxId - perimeter + 1
    local minId = side * side - 4 * side + 5

    -- dump(perimeter, "周长")
    -- dump(maxId, "最大id")
    -- dump(minId, "最小id")

    local sideL = side - 1
    local topStartIndex = minId 
    local rightStartIndex = minId  + sideL
    local bottomStartIndex = minId  + sideL * 2
    local leftStartIndex = minId + sideL * 3

    -- dump(topStartIndex, "上")
    -- dump(rightStartIndex, "右")
    -- dump(bottomStartIndex, "下")
    -- dump(leftStartIndex, "左")

    local q = (side - 1 )/2
    local maxIdGridX = centerX - q
    local maxIdGridY = centerY + q

    -- dump(maxIdGridX, "maxIdGridX")
    -- dump(maxIdGridY, "maxIdGridY")

    if topStartIndex <= index and index < rightStartIndex then 
        return cc.p(maxIdGridX + index - minId +1 , maxIdGridY)
    end

    if rightStartIndex <= index and index < bottomStartIndex then 
        return cc.p(maxIdGridX + sideL , maxIdGridY -(index - minId + 1 - sideL ))
    end

    if bottomStartIndex <= index and index < leftStartIndex then 
        return cc.p(maxIdGridX + sideL - (index - minId + 1 - 2*sideL) , maxIdGridY - sideL)
    end

    return cc.p(maxIdGridX , maxIdGridY - ( sideL - (index - minId + 1 - sideL*3 )))
end

--[[********************************************************************************************
 * GetIndexByGridWithMapSize -- 通过 x,y 获得 index                                             *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       x         : 格子的x                                                                    *
 *       y         : 格子的y                                                                    *
 *       mapWidth  : 地图宽度                                                                   *
 *       mapHeight : 地图高度                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function SkyInnerCityCtrl:GetIndexByGridWithMapSize(x, y, mapWidth, mapHeight)
    --地图中心点 x y 
    local centerX = math.ceil(mapWidth / 2)
    local centerY = math.ceil(mapHeight / 2)
    return self:GetIndexByGridWithCenter(x, y, centerX, centerY)
end

--[[********************************************************************************************
 * GetIndexByGridWithCenter -- 通过 x,y 获得 index                                              *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       x         : 格子的x                                                                    *
 *       y         : 格子的y                                                                    *
 *       centerX   : 地图中心点x                                                                 *
 *       centerY   : 地图中心点y                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function SkyInnerCityCtrl:GetIndexByGridWithCenter(x, y, centerX, centerY)
    --中心点直接返回1
    if centerX == x and centerY == y then 
        return 1
    end

    --要计算的点所在 第几圈
    local q = math.max(math.abs(centerX-x), math.abs(centerY-y)) + 1
    -- dump(q, "圈数")

    --计算当前圈的周长
    -- local perimeter = (q-1)*8
    -- dump(perimeter, "周长")

    --计算当前圈最大的id数
    -- [（前项 + 后项）* 项数 / 2 ] * 8 - [ 8 * 项数 ] + 1
    -- 前项始终为2 后项是当前圈数 
    -- 项数 = 当前圈数 - 1
    -- 最后加1 是个特殊处理，第一圈只有1个格子
    -- (q+2)*(q-1)/2*8 - (q-1)*8 + 1
    -- local maxId = q*q*4 - q*4 + 1
    -- local minId = maxId - perimeter + 1

    --合并多项式
    local minId = q*q*4 - q*12 + 10

    -- dump(maxId, "最大id")
    -- dump(minId, "最小id")
    --边长
    -- local side = q*2 - 1
    --边长减1
    -- local sideL = side - 1

    local sideL = q*2 - 2

    --根据xy的四个象限关系，计算目标点在周长中的第几个格子
    local l = centerX - q + 1
    local r = centerX + q - 1
    local t = centerY + q - 1
    local b = centerY - q + 1

    local index = 0
    if l == x then 
        -- dump("左")
        index = sideL*3 + y - b -1
        return minId + index
    end

    if r == x then 
        -- dump("右")
        index = sideL + t - y - 1
        return minId + index
    end

    if t == y then 
        -- dump("上") 
        index = x - l - 1
        return minId + index
    end

    if b == y then 
        -- dump("下")
        index = sideL*2 + r - x - 1
        return minId + index
    end
end

return SkyInnerCityCtrl