-- @Author: yanwei
-- @Date: 2021-07-22 18:04:18
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-07-22 18:04:18
-- 宠物Debug
local Debug = {
    Debug = false,
    ['nightPet.list'] = {
        list = {
            {
                baseId = '52260921',
                level = '3',
                stage = '1',
                train = '0',
                exp = '5'
            },
            {
                baseId = '52260922',
                level = '20',
                stage = '2',
                train = '0',
                exp = '5'
            },
            {
                baseId = '52260923',
                level = '1',
                stage = '1',
                train = '0',
                exp = '5'
            }
        }
    },
    ['nightPet.itemMerge'] = {
        petObj = {
            baseId = '52260924',
            level = '1',
            stage = '1',
            train = '0',
            exp = '5'
        }
    },
    ['nightPet.upgrade'] = {
        level = 2,
        exp = 6
    },
    ['nightPet.upStage'] = {
        petObj = {
            baseId = '52260921',
            level = '2',
            stage = '3',
            train = '0',
            exp = '8'
        }
    }
}

return Debug