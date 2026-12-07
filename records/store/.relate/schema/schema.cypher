CREATE FULLTEXT INDEX `recordSearch` FOR (n:`Record`) ON EACH [n.`title`, n.`text`] OPTIONS {indexConfig: {`fulltext.analyzer`: 'standard-no-stop-words',`fulltext.eventually_consistent`: false}};
CREATE RANGE INDEX `record_former_id` FOR (n:`Record`) ON (n.`former_id`);
CREATE RANGE INDEX `record_id` FOR (n:`Record`) ON (n.`id`);
CREATE RANGE INDEX `record_recorded_at` FOR (n:`Record`) ON (n.`recorded_at`);
CREATE FULLTEXT INDEX `sectionSearch` FOR (n:`Section`) ON EACH [n.`key`, n.`text`] OPTIONS {indexConfig: {`fulltext.analyzer`: 'standard-no-stop-words',`fulltext.eventually_consistent`: false}};
