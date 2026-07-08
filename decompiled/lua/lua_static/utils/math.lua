-- @Author: tangwen
-- @Date:   2019-05-24 15:31:39
-- @Last Modified by:   tangwen
-- @Last Modified time: 2020-02-04 17:20:46

math.pio2 = math.pi / 2
math.pio4 = math.pi / 4
math.pim2 = math.pi * 2
math.pim4 = math.pi * 4

function math.numInRange( num,minNum,maxNum )
    return math.max(math.min(maxNum,num),minNum)
end